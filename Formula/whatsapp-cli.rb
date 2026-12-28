class WhatsappCli < Formula
  desc "Command-line interface for WhatsApp using whatsmeow"
  homepage "https://github.com/vicentereig/whatsapp-cli"
  version "1.3.5"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/vicentereig/whatsapp-cli/releases/download/v#{version}/whatsapp-cli-darwin-amd64.tar.gz"
      sha256 "038db7497f68c4e38ebde4ec04f5e4697061645acfabae25d7a1d6f23d5c54b6"
    end
    on_arm do
      url "https://github.com/vicentereig/whatsapp-cli/releases/download/v#{version}/whatsapp-cli-darwin-arm64.tar.gz"
      sha256 "ebea6db9e6f8bb979f6a7edd0fd6bf2f05d0a101ab71cc8e62b4435b94c6b7f5"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/vicentereig/whatsapp-cli/releases/download/v#{version}/whatsapp-cli-linux-amd64.tar.gz"
      sha256 "54f97d051010a9bbb73aed4d2593558029838797223eb87c37306bac41ebd164"
    end
    on_arm do
      url "https://github.com/vicentereig/whatsapp-cli/releases/download/v#{version}/whatsapp-cli-linux-arm64.tar.gz"
      sha256 "85102a8ac2a713d85a953506bb5a3ef2c962492da308a651d09fe940337ae8ff"
    end
  end

  def install
    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "amd64"
    bin.install "whatsapp-cli-#{os}-#{arch}" => "whatsapp"
    bin.install_symlink "whatsapp" => "whatsapp-cli"
  end

  test do
    output = shell_output("#{bin}/whatsapp version")
    assert_match version.to_s, output
    assert_equal output, shell_output("#{bin}/whatsapp-cli version")
  end
end
