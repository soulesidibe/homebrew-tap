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
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.3/loop-0.5.3-macos-arm64.tar.gz"
      sha256 "bff83882c9dfea5ebb18414145c1af7fb896d8bb13df1796d5f1411d3d4199e4"
    end
    on_intel do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.3/loop-0.5.3-macos-x64.tar.gz"
      sha256 "d2d9d084d9093f69455ce0466a538813a2666c0e8628e39c243aa4b6408c5d02"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.3/loop-0.5.3-linux-arm64.tar.gz"
      sha256 "94a8f6631488b748ef3f9530ee442603fd63e3aba58083e0f97fa90899ce0e22"
    end
    on_intel do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.3/loop-0.5.3-linux-x64.tar.gz"
      sha256 "4dfabbc85e874d7d1d041d63bb884ee68f77c20ab1102c15aef7ae08e9a69b4f"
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
