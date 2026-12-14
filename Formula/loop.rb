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
    on_arm do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.1/loop-0.5.1-macos-arm64.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
    on_intel do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.1/loop-0.5.1-macos-x64.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.1/loop-0.5.1-linux-arm64.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
    on_intel do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.1/loop-0.5.1-linux-x64.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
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
