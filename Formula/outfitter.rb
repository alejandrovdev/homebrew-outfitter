class Outfitter < Formula
  desc "Equip a project for an agent: tools, a dedicated browser, keys out of the chat"
  homepage "https://github.com/alejandrovdev/outfitter"
  url "https://github.com/alejandrovdev/outfitter.git",
      tag:      "v0.2.1",
      revision: "b3603a5bb4ad14755fa51d35288a06b927e9ef03"
  license "MIT"
  head "https://github.com/alejandrovdev/outfitter.git", branch: "main"
  deprecate! date: "2026-12-19", because: "is replaced by wyvern squire and wyvern warden"

  depends_on :macos
  depends_on "python@3.15"

  def python
    formula_opt_bin("python@3.15")/"python3.15"
  end

  def install
    libexec.install "outfitter"
    (bin/"outfitter").write <<~SH
      #!/bin/bash
      exec "#{python}" -I -c 'import sys; sys.path.insert(0, sys.argv.pop(1)); from outfitter.cli import main; sys.exit(main(sys.argv[1:]))' "#{libexec}" "$@"
    SH
  end

  def caveats
    <<~EOS
      Set up once (it installs the skill), then equip each project from its folder:
        outfitter install
        cd ~/path/to/project && outfitter install --scope workspace
      The browser server needs Node 20 or newer (npx); outfitter doctor checks it.
    EOS
  end

  test do
    assert_match "outfitter", shell_output("#{bin}/outfitter --version")
    ENV["HOME"] = testpath
    ENV["OUTFITTER_HOME"] = testpath/".outfitter"
    ENV["OUTFITTER_SKILLS_DIR"] = testpath/"skills"
    system bin/"outfitter", "install", "--yes"
    assert_path_exists testpath/"skills/outfitter/SKILL.md"
    system bin/"outfitter", "uninstall", "--purge", "--yes"
    refute_path_exists testpath/".outfitter"
  end
end
