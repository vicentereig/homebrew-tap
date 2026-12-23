#!/usr/bin/env python3
"""Update Formula/hammerhead.rb in the tap containing this script."""

import argparse
import hashlib
import json
from pathlib import Path
import re
import sys
import tempfile
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, Request, build_opener


REPO = "vicentereig/hammerhead-cli"
HOMEPAGE = f"https://github.com/{REPO}"
LATEST_RELEASE = f"https://api.github.com/repos/{REPO}/releases/latest"
FORMULA = Path(__file__).resolve().parents[1] / "Formula" / "hammerhead.rb"
INTEL = "hammerhead-darwin-amd64.tar.gz"
ARM = "hammerhead-darwin-arm64.tar.gz"
ARCHIVES = (INTEL, ARM)
VERSION = r"(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)"
SHA_RECORD = re.compile(r"([0-9A-Fa-f]{64}) [ *](.+)")


class HTTPSOnlyRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if urlsplit(newurl).scheme != "https":
            raise ValueError("Release download redirected to a non-HTTPS URL")
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def open_release_file(url, name, release_dir, accept="application/octet-stream"):
    if release_dir is not None:
        return (release_dir / name).open("rb")
    request = Request(url, headers={"Accept": accept, "User-Agent": "hammerhead-tap-updater"})
    return build_opener(HTTPSOnlyRedirect()).open(request, timeout=30)


def checksums(manifest):
    hashes = {}
    for line in manifest.splitlines():
        if not line.strip():
            continue
        record = SHA_RECORD.fullmatch(line)
        if record is None:
            raise ValueError("Malformed SHA-256 record in checksums.txt")
        digest, name = record.groups()
        if name in ARCHIVES:
            if name in hashes:
                raise ValueError(f"Duplicate checksum for {name}")
            hashes[name] = digest.lower()
    for name in ARCHIVES:
        if name not in hashes:
            raise ValueError(f"Missing checksum for {name}")
    return hashes


def render_formula(version, download, hashes):
    return f'''class Hammerhead < Formula
  desc "Browse Karoo routes and archive rides from Hammerhead Dashboard"
  homepage "{HOMEPAGE}"
  version "{version}"
  license "MIT"

  depends_on :macos

  on_macos do
    on_intel do
      url "{download}/{INTEL}"
      sha256 "{hashes[INTEL]}"
    end
    on_arm do
      url "{download}/{ARM}"
      sha256 "{hashes[ARM]}"
    end
  end

  def install
    bin.install "hammerhead"
  end

  test do
    assert_equal "hammerhead #{{version}}", shell_output("#{{bin}}/hammerhead --version").strip
    assert_match "Usage:", shell_output("#{{bin}}/hammerhead --help")
  end
end
'''


def update(release_dir):
    if FORMULA.parent.is_symlink() or FORMULA.is_symlink():
        raise ValueError("The formula and its directory must not be symlinks")

    with open_release_file(LATEST_RELEASE, "release.json", release_dir,
                           accept="application/vnd.github+json") as response:
        release = json.load(response)
    tag = release.get("tag_name")
    if (release.get("draft") is not False or release.get("prerelease") is not False
            or not isinstance(tag, str) or re.fullmatch(f"v{VERSION}", tag) is None):
        raise ValueError("Latest release must be a published stable vMAJOR.MINOR.PATCH tag")

    version = tag[1:]
    current = FORMULA.read_text(encoding="utf-8") if FORMULA.exists() else None
    if current is not None:
        versions = re.findall(r'^\s*version[ \t]+"([^"]+)"[ \t]*$', current, re.MULTILINE)
        if len(versions) != 1 or re.fullmatch(VERSION, versions[0]) is None:
            raise ValueError("Cannot determine the existing formula version")
        if tuple(map(int, version.split("."))) < tuple(map(int, versions[0].split("."))):
            print(f"Keeping Hammerhead {versions[0]}; latest release is older ({version})")
            return

    download = f"{HOMEPAGE}/releases/download/{tag}"
    with open_release_file(f"{download}/checksums.txt", "checksums.txt", release_dir) as response:
        hashes = checksums(response.read().decode("utf-8"))
    for name in ARCHIVES:
        digest = hashlib.sha256()
        with open_release_file(f"{download}/{name}", name, release_dir) as response:
            for chunk in iter(lambda: response.read(1024 * 1024), b""):
                digest.update(chunk)
        if digest.hexdigest() != hashes[name]:
            raise ValueError(f"SHA-256 mismatch for {name}")

    updated = render_formula(version, download, hashes)
    if updated == current:
        print(f"Hammerhead {version} formula is current")
        return

    FORMULA.parent.mkdir(exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8",
                                     dir=FORMULA.parent, delete=False) as output:
        temporary = Path(output.name)
        try:
            output.write(updated)
            output.close()
            temporary.chmod(0o644)
            temporary.replace(FORMULA)
        finally:
            temporary.unlink(missing_ok=True)
    print(f"Updated Formula/hammerhead.rb to {version}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--release-dir", type=Path,
                        help="read release.json, checksums.txt and both archives from this directory")
    args = parser.parse_args()
    try:
        update(args.release_dir)
    except (OSError, ValueError) as error:
        print(f"Update failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
