class Hammerhead < Formula
  desc "Browse Karoo routes and archive rides from Hammerhead Dashboard"
  homepage "https://github.com/vicentereig/hammerhead-cli"
  version "0.2.0"
  license "MIT"

  depends_on :macos

  on_macos do
    on_intel do
      url "https://github.com/vicentereig/hammerhead-cli/releases/download/v0.2.0/hammerhead-darwin-amd64.tar.gz"
      sha256 "8ab34df85864a7f7a1cb157eb9e21d576d1df22c44dd4d6e74dc11705af5e8f7"
    end
    on_arm do
      url "https://github.com/vicentereig/hammerhead-cli/releases/download/v0.2.0/hammerhead-darwin-arm64.tar.gz"
      sha256 "667b82ba2764279a992d8712b1b655a3e180d46c315510794f95adfd6e3e7129"
    end
  end

  def install
    bin.install "hammerhead"
  end

  test do
    assert_equal "hammerhead #{version}", shell_output("#{bin}/hammerhead --version").strip
    assert_match "Usage:", shell_output("#{bin}/hammerhead --help")
  end
end
