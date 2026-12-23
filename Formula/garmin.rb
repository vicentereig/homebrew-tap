class Garmin < Formula
  desc "CLI for Garmin Connect API - activities, health metrics, and more"
  homepage "https://github.com/vicentereig/garmin-cli"
  version "2.3.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.3.0/garmin-darwin-amd64.tar.gz"
      sha256 "0c6ef178234b6c00c64ad4c401710d367158f592eccb8ded2305d4a6f6d9d7ed"
    end
    on_arm do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.3.0/garmin-darwin-arm64.tar.gz"
      sha256 "c1f1584feb9ba051f8cc305059b93ddda9debe7444566f7e46113b5ee80d5be0"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.3.0/garmin-linux-amd64.tar.gz"
      sha256 "d154d0e32e334af0f5756d1c7e4309d09d3ca4a32ad73b53c2949ec732d1236d"
    end
    on_arm do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.3.0/garmin-linux-arm64.tar.gz"
      sha256 "859c0e803c51a8445e1d81544f94e8c219c9d762ac3e9b0fc5af00c15a0b2b92"
    end
  end

  def install
    if OS.mac?
      if Hardware::CPU.intel?
        bin.install "garmin-darwin-amd64" => "garmin"
      else
        bin.install "garmin-darwin-arm64" => "garmin"
      end
    elsif OS.linux?
      if Hardware::CPU.intel?
        bin.install "garmin-linux-amd64" => "garmin"
      else
        bin.install "garmin-linux-arm64" => "garmin"
      end
    end
  end

  test do
    assert_match "garmin", shell_output("#{bin}/garmin --help")
  end
end
