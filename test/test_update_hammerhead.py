import hashlib
import io
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile
import tempfile
import unittest


STAGE = Path(__file__).resolve().parents[1]
ARCHIVES = ("hammerhead-darwin-amd64.tar.gz", "hammerhead-darwin-arm64.tar.gz")


class TapUpdaterTest(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory(dir=STAGE)
        self.addCleanup(temporary.cleanup)
        self.workspace = Path(temporary.name)
        self.tap = self.workspace / "tap"
        self.script = self.tap / "script" / "update-hammerhead.py"
        self.script.parent.mkdir(parents=True)
        shutil.copyfile(STAGE / "script" / self.script.name, self.script)
        self.formula = self.tap / "Formula" / "hammerhead.rb"
        self.release = self.workspace / "release"
        self.release.mkdir()
        self.manifest = self.release / "checksums.txt"
        self.hashes = {}
        for name in ARCHIVES:
            archive = self.release / name
            payload = name.encode()
            with tarfile.open(archive, "w:gz") as tar:
                executable = tarfile.TarInfo("hammerhead")
                executable.mode = 0o755
                executable.size = len(payload)
                tar.addfile(executable, io.BytesIO(payload))
            self.hashes[name] = hashlib.sha256(archive.read_bytes()).hexdigest()
        self.manifest.write_text("".join(
            f"{self.hashes[name]} {'*' if index else ' '}{name}\n"
            for index, name in enumerate(ARCHIVES)
        ), encoding="utf-8")
        self.set_release("v0.1.0")

    def set_release(self, tag, *, draft=False, prerelease=False):
        (self.release / "release.json").write_text(json.dumps({
            "tag_name": tag, "draft": draft, "prerelease": prerelease,
        }), encoding="utf-8")

    def run_updater(self, *, success=True):
        result = subprocess.run(
            [sys.executable, str(self.script), "--release-dir", str(self.release)],
            cwd=self.workspace, capture_output=True, text=True, check=False,
        )
        self.assertEqual(result.returncode, 0 if success else 1, result.stderr)
        return result

    def test_create_and_repeat(self):
        self.run_updater()
        formula = self.formula.read_text(encoding="utf-8")
        self.assertIn('version "0.1.0"', formula)
        self.assertIn('license "MIT"', formula)
        self.assertIn("depends_on :macos", formula)
        self.assertIn('bin.install "hammerhead"', formula)
        self.assertIn('shell_output("#{bin}/hammerhead --help")', formula)
        for block, name in zip(("on_intel", "on_arm"), ARCHIVES):
            self.assertIn(
                f'    {block} do\n'
                f'      url "https://github.com/vicentereig/hammerhead-cli/releases/download/v0.1.0/{name}"\n'
                f'      sha256 "{self.hashes[name]}"\n',
                formula,
            )
        self.assertEqual(set(self.tap.rglob("*.rb")), {self.formula})
        before = self.formula.stat().st_ino
        self.assertIn("is current", self.run_updater().stdout)
        self.assertEqual(self.formula.stat().st_ino, before)

    def test_upgrade_and_skip_older_release(self):
        self.run_updater()
        self.set_release("v0.10.0")
        self.run_updater()
        upgraded = self.formula.read_bytes()
        self.assertIn(b'version "0.10.0"', upgraded)
        self.assertIn(b"/download/v0.10.0/", upgraded)
        self.set_release("v0.9.9")
        self.manifest.unlink()
        self.assertIn("latest release is older", self.run_updater().stdout)
        self.assertEqual(self.formula.read_bytes(), upgraded)

    def test_reject_either_corrupt_archive_without_changing_formula(self):
        self.run_updater()
        published = self.formula.read_bytes()
        self.set_release("v0.2.0")
        for name in ARCHIVES:
            with self.subTest(name=name):
                archive = self.release / name
                original = archive.read_bytes()
                archive.write_bytes(original + b"corrupt")
                self.assertIn(f"SHA-256 mismatch for {name}", self.run_updater(success=False).stderr)
                self.assertEqual(self.formula.read_bytes(), published)
                archive.write_bytes(original)

    def test_reject_duplicate_missing_and_malformed_checksums(self):
        amd64, _ = self.manifest.read_text(encoding="utf-8").splitlines()
        for manifest, error in (
            (f"{amd64}\n{amd64}\n", "Duplicate checksum"),
            (f"{amd64}\n", "Missing checksum"),
            ("not-a-hash\n", "Malformed SHA-256 record"),
        ):
            with self.subTest(error=error):
                self.manifest.write_text(manifest, encoding="utf-8")
                self.assertIn(error, self.run_updater(success=False).stderr)
                self.assertFalse(self.formula.exists())

    def test_reject_unstable_releases(self):
        for tag, flags in (
            ("v0.1.0", {"draft": True}),
            ("v0.1.0", {"prerelease": True}),
            ("v0.1.0-rc.1", {}),
        ):
            with self.subTest(tag=tag, flags=flags):
                self.set_release(tag, **flags)
                self.assertIn("published stable", self.run_updater(success=False).stderr)
                self.assertFalse(self.formula.exists())


if __name__ == "__main__":
    unittest.main()
