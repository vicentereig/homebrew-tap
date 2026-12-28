class Garmin < Formula
  desc "CLI for Garmin Connect API - activities, health metrics, and more"
  homepage "https://github.com/vicentereig/garmin-cli"
  version "2.5.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.5.0/garmin-darwin-amd64.tar.gz"
      sha256 "e52ba7483b69cda9d3ed4cbfbfcc47d2d6f970fb003b27455c354f74ec7f96bf"
    end
    on_arm do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.5.0/garmin-darwin-arm64.tar.gz"
      sha256 "f209499e81c1fe25682fb0489aad6c7b8d4747d359d3ebbd681ffeebc99512d4"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.5.0/garmin-linux-amd64.tar.gz"
      sha256 "b118c08717736ad863b4c1a0580c60e1b020ed3fb4e64cbf7a108ddff3fbffe1"
    end
    on_arm do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.5.0/garmin-linux-arm64.tar.gz"
      sha256 "d4bd9aa3638c2918b8928b9c74aeb586e8f0123d389bd0d749a6dd4990ae5753"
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
