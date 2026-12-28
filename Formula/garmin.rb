class Garmin < Formula
  desc "CLI for Garmin Connect API - activities, health metrics, and more"
  homepage "https://github.com/vicentereig/garmin-cli"
  version "2.4.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.4.0/garmin-darwin-amd64.tar.gz"
      sha256 "b99b2fb09c162c07c5ee9d4fb7802b78292b6676482ea2b7a7b108174d4d0e13"
    end
    on_arm do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.4.0/garmin-darwin-arm64.tar.gz"
      sha256 "5968a4fba91e996120af3699056813fb6b1aa8f21ca10e0a117eab3fe69ca5c3"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.4.0/garmin-linux-amd64.tar.gz"
      sha256 "06f0414bdf3761fb527cdf9c831841f8350fd63f5443f253a0f29de6c06d8a0b"
    end
    on_arm do
      url "https://github.com/vicentereig/garmin-cli/releases/download/v2.4.0/garmin-linux-arm64.tar.gz"
      sha256 "e48b09c30c165725aace77d6ad615e6522a2d6f2b83f5083f155f90deabaf14f"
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
