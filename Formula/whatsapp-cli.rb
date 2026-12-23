class WhatsappCli < Formula
  desc "Command-line interface for WhatsApp using whatsmeow"
  homepage "https://github.com/vicentereig/whatsapp-cli"
  version "1.3.4"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/vicentereig/whatsapp-cli/releases/download/v#{version}/whatsapp-cli-darwin-amd64.tar.gz"
      sha256 "2bc2adf69625a233666c729d69c3fe282552a68fac4664a6f8f6f0d7071da493"
    end
    on_arm do
      url "https://github.com/vicentereig/whatsapp-cli/releases/download/v#{version}/whatsapp-cli-darwin-arm64.tar.gz"
      sha256 "62487b9d58cdbd4a07b64daf35f66d0c9f22a9ce4f26a52920e887fe1fcbc98a"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/vicentereig/whatsapp-cli/releases/download/v#{version}/whatsapp-cli-linux-amd64.tar.gz"
      sha256 "1dd5e54490d849a3d24cbf9050a7c904b4e12c3c1cb2b088c713fbaa2917b748"
    end
    on_arm do
      url "https://github.com/vicentereig/whatsapp-cli/releases/download/v#{version}/whatsapp-cli-linux-arm64.tar.gz"
      sha256 "69e7df372339bcd4939eeced1560ab79c20f3056c9fb4df5a3300ded3f9481c2"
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
