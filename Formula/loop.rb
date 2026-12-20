class Loop < Formula
  desc "Issue execution harness that runs coding agents on tracker issues"
  homepage "https://github.com/soulesidibe/Loop"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  # The release archives carry their own Java runtime in runtime/, which bin/loop picks
  # before JAVA_HOME and the PATH, so the formula needs no Java dependency.
  # .github/scripts/bump.sh rewrites each url and the sha256 line right after it.
  on_macos do
    # Homebrew no longer supports Intel Macs, and the Homebrew 5 they keep reads the version of
    # loop-<version>-macos-x64.tar.gz as 64. The Intel url stays so the formula loads there and
    # this requirement refuses it. Intel Macs use install.sh.
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.5/loop-0.5.5-macos-arm64.tar.gz"
      sha256 "28ba176a1e4f3a2f240646fcdee4fff6094edebf5fed69180c39ccad0f6b763e"
    end
    on_intel do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.5/loop-0.5.5-macos-x64.tar.gz"
      sha256 "e086faf98c28a5456391a1ab743a5d786a4b5285a6d3e488c61c036f5d99d397"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.5/loop-0.5.5-linux-arm64.tar.gz"
      sha256 "a74b41746bd5ba3adbfad621c9095e046af977a635b56e4b58ac76575936966a"
    end
    on_intel do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.5/loop-0.5.5-linux-x64.tar.gz"
      sha256 "b7bb862935b2642981cf9801f96c062dc52108919019eaf4a915f1515ebf6034"
    end
  end

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/loop"
  end

  def caveats
    <<~EOS
      Stop Loop with `loop stop` before `brew upgrade soulesidibe/tap/loop`.
      A run's agents call the launcher through its versioned Cellar path,
      which the upgrade's cleanup deletes.
    EOS
  end

  test do
    # No JAVA_HOME and no Java on the PATH, as when an agent calls the launcher.
    # bin/loop also checks the symlink, which the launcher follows to find its home.
    [libexec/"bin/loop", bin/"loop"].each do |launcher|
      output = shell_output("env -u JAVA_HOME PATH=/usr/bin:/bin #{launcher} --version")
      assert_match version.to_s, output
    end
  end
end
