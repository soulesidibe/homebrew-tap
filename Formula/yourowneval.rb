class Yourowneval < Formula
  desc "Shows which rules of your CLAUDE.md were followed in your own Claude Code logs."
  homepage "https://github.com/soulesidibe/yourowneval"
  version "0.0.4"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/soulesidibe/yourowneval/releases/download/v0.0.4/yourowneval-aarch64-apple-darwin.tar.xz"
      sha256 "5dc58828774b2d16d74b63b27319a2d4dde7719dc1578e9547f2b7926aebbeaf"
    end
    if Hardware::CPU.intel?
      url "https://github.com/soulesidibe/yourowneval/releases/download/v0.0.4/yourowneval-x86_64-apple-darwin.tar.xz"
      sha256 "ea201126a037ecf2b6c682ed5a0ac295bc76bba3ab71508931a63f55c1dd5325"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/soulesidibe/yourowneval/releases/download/v0.0.4/yourowneval-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "1e4b7519b40ee43a905def148c6022b433ac3ff9eb3a43944b5a0e804ab6e98d"
    end
    if Hardware::CPU.intel?
      url "https://github.com/soulesidibe/yourowneval/releases/download/v0.0.4/yourowneval-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "9d8b5cb9df03b2b28440b26419ceee37bed36a1d8ec38274edf4a8c0fb61880a"
    end
  end
  license "Apache-2.0"

  BINARY_ALIASES = {
    "aarch64-apple-darwin": {},
    "aarch64-unknown-linux-gnu": {},
    "x86_64-apple-darwin": {},
    "x86_64-pc-windows-gnu": {},
    "x86_64-unknown-linux-gnu": {}
  }

  def target_triple
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"

    "#{cpu}-#{os}"
  end

  def install_binary_aliases!
    BINARY_ALIASES[target_triple.to_sym].each do |source, dests|
      dests.each do |dest|
        bin.install_symlink bin/source.to_s => dest
      end
    end
  end

  def install
    if OS.mac? && Hardware::CPU.arm?
      bin.install "yourowneval"
    end
    if OS.mac? && Hardware::CPU.intel?
      bin.install "yourowneval"
    end
    if OS.linux? && Hardware::CPU.arm?
      bin.install "yourowneval"
    end
    if OS.linux? && Hardware::CPU.intel?
      bin.install "yourowneval"
    end

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end
end
