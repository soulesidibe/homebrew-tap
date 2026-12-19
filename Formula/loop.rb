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
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.4/loop-0.5.4-macos-arm64.tar.gz"
      sha256 "e448768a407416a2b759ef2d2f82ce25dc9998ba3c1afc142e3bfb6496247f95"
    end
    on_intel do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.4/loop-0.5.4-macos-x64.tar.gz"
      sha256 "e13e8c0145a7b6f7c89939793270544b4cd816dc3949b12db8eb6381d4afe49b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.4/loop-0.5.4-linux-arm64.tar.gz"
      sha256 "94f2ed51f48b4ebc94e7932f45f24844b4330bb1b0e7246268e6a44bd6433190"
    end
    on_intel do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.4/loop-0.5.4-linux-x64.tar.gz"
      sha256 "cef5bcab9217a69d9ed728dd2db19ca240cc9563ced52bd1d2db0415e83dc467"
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
