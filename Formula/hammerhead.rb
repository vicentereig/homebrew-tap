class Hammerhead < Formula
  desc "Browse Karoo routes and archive rides from Hammerhead Dashboard"
  homepage "https://github.com/vicentereig/hammerhead-cli"
  version "0.1.0"
  license "MIT"

  depends_on :macos

  on_macos do
    on_intel do
      url "https://github.com/vicentereig/hammerhead-cli/releases/download/v0.1.0/hammerhead-darwin-amd64.tar.gz"
      sha256 "aabca0c6d1a87e9f7e0587fec5a88c7ca164c354bc2901e394147984ca3d263c"
    end
    on_arm do
      url "https://github.com/vicentereig/hammerhead-cli/releases/download/v0.1.0/hammerhead-darwin-arm64.tar.gz"
      sha256 "59954af6d56af5669fecc50f15d0e08b266ac69c862b2c71f1e10b20770c8768"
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
