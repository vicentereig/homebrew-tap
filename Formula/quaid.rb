class Quaid < Formula
  desc "Local project memory for Codex and BB backed by Git history"
  homepage "https://github.com/vicentereig/quaid"
  url "https://github.com/vicentereig/quaid/archive/ef70ae3b921e789f93c1aa50483383a677355be2.tar.gz"
  version "0.2.0"
  sha256 "74aca7fb2ff692b4d8bd1371620b4a5efc3e7ab739c92759ae3daf14bb893b7b"
  license "MIT"

  depends_on "python@3.14"

  uses_from_macos "git"

  def install
    python = formula_opt_bin("python@3.14")/"python3.14"
    inreplace "bin/quaid", "#!/usr/bin/env python3", "#!#{python} -IB"
    (libexec/"bin").install "bin/quaid"
    (libexec/"memory").install Dir["memory/*.py"]
    libexec.install "bb-plugin-quaid"
    bin.install_symlink libexec/"bin/quaid"
    doc.install "MEMORY.md"
  end

  def caveats
    <<~EOS
      Homebrew leaves your hooks and settings unchanged. In each trusted Git
      checkout, run the Homebrew installer and review commands in Codex /hooks.
        #{opt_bin}/quaid install
      Repeat after upgrades to refresh ~/.local/bin/quaid.

      For the optional BB plugin (BB 0.52+ and Node.js 22.6+), build from a
      writable copy and keep it in place:
        mkdir -p ~/.local/share/bb-plugin-quaid
        cp -R "#{opt_libexec}/bb-plugin-quaid/." ~/.local/share/bb-plugin-quaid/
        chmod -R u+w ~/.local/share/bb-plugin-quaid
        cd ~/.local/share/bb-plugin-quaid
        npm ci --ignore-scripts
        npm run build
        bb plugin install .
    EOS
  end

  test do
    ENV["HOME"] = testpath
    ENV.delete("QUAID_HOME")
    system "git", "init", "-q"
    (testpath/"cache.txt").write "local only\n"
    system "git", "add", "cache.txt"
    subject = "Keep the cache local for offline lookup"
    system "git", "-c", "user.name=Quaid", "-c", "user.email=quaid@example.com", "commit", "-qm", subject
    commit = shell_output("git rev-parse HEAD").strip

    assert_equal ["quaid"], bin.children(false).map(&:to_s)
    assert_equal "quaid #{version}", shell_output("#{bin}/quaid --version").strip
    evidence = "[git #{commit[0, 12]}] #{subject}"
    assert_match evidence, shell_output("#{bin}/quaid")
    assert_equal "disabled", shell_output("#{bin}/quaid status").strip
    system bin/"quaid", "install"
    assert_path_exists testpath/".codex/hooks.json"
    snapshot = testpath/".local/bin/quaid"
    python = formula_opt_bin("python@3.14")/"python3.14"
    assert_equal "#!#{python} -I", snapshot.open(&:readline).chomp
    assert_equal "registered", shell_output("#{snapshot} status").strip
    assert_equal "registered", shell_output("#{bin}/quaid status").strip
    assert_match evidence, shell_output("#{bin}/quaid recall offline")
    assert_match evidence, shell_output("#{snapshot} recall offline")
    assert_path_exists libexec/"bb-plugin-quaid/package-lock.json"
    assert_path_exists libexec/"bb-plugin-quaid/server.ts"
  end
end
