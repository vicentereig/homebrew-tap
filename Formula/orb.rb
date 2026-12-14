class Orb < Formula
  desc "Orb billing forensics from the terminal"
  homepage "https://github.com/vicentereig/orb"
  version "0.2.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/vicentereig/orb/releases/download/v0.2.0/orb-darwin-arm64.tar.gz"
      sha256 "9cc813f7f868fe28b250cef87b3651f3682a00b2ec9c59035b605247c118adcb"
    else
      url "https://github.com/vicentereig/orb/releases/download/v0.2.0/orb-darwin-amd64.tar.gz"
      sha256 "aa46abc402b0b4d31caa9455037d6e64242f72c2fe7c5dc82e063fbc427c528e"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/vicentereig/orb/releases/download/v0.2.0/orb-linux-arm64.tar.gz"
      sha256 "71ccfd9b58413c788cda020b45dc2e15e52c9127341f54c7ef4e408b5eecef86"
    else
      url "https://github.com/vicentereig/orb/releases/download/v0.2.0/orb-linux-amd64.tar.gz"
      sha256 "201d38065619ca551414de72096b8b26a9d4652a54df79fcdd742ed88b1b8324"
    end
  end

  def install
    bin.install Dir["orb-*"].first => "orb"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/orb version")
  end
end
