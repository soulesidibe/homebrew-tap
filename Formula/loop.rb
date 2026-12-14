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
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.2/loop-0.5.2-macos-arm64.tar.gz"
      sha256 "de779b5723d55f7dd3776ab16b0813fc02bee48f50e5cf64bb2c7dab0cf3623f"
    end
    on_intel do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.2/loop-0.5.2-macos-x64.tar.gz"
      sha256 "77d39e1e7becd96d40c934f7060d68e4a05c06e783e7627c454dc397eb768a69"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.2/loop-0.5.2-linux-arm64.tar.gz"
      sha256 "ea9bbe4b50ea8811983bff91d8e808555929ed16ca0e9b683bd785ddc5c982d7"
    end
    on_intel do
      url "https://github.com/soulesidibe/Loop/releases/download/0.5.2/loop-0.5.2-linux-x64.tar.gz"
      sha256 "8b72570e194a6e21beed8c99984aaf1bf1283734735762728e796070c410388d"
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
