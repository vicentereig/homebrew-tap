class Garmin < Formula
  desc "CLI for Garmin Connect API - activities, health metrics, and more"
  homepage "https://github.com/vicentereig/garmin-cli"
  version "2.3.1"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.3.1/garmin-darwin-amd64.tar.gz"
      sha256 "cf5fd9e4a171d085932bed48a5016cd79b552fc9157ac9edd5bb4a6fc412c564"
    end
    on_arm do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.3.1/garmin-darwin-arm64.tar.gz"
      sha256 "af595f13c5388d8a4707f8bee45f45ad3d010d146a5a3db4b745acbfb6a68b8a"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.3.1/garmin-linux-amd64.tar.gz"
      sha256 "519ca8f3202f97b85f83baaab8f73542ceb6ddca8cd70a679de2b0a689d16fdf"
    end
    on_arm do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.3.1/garmin-linux-arm64.tar.gz"
      sha256 "3b8dae1aba0948067c5c552581c57fc2f5ce1a24cd6a7fcb8031f21ed468a42b"
    end
  end

  def install
    bin.install "garmin"
    bin.install_symlink "garmin" => "garmin-cli"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/garmin --version")
    assert_equal shell_output("#{bin}/garmin --version"), shell_output("#{bin}/garmin-cli --version")
  end
end
