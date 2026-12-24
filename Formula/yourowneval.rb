class Yourowneval < Formula
  desc "Shows which rules of your CLAUDE.md were followed in your own Claude Code logs."
  homepage "https://github.com/soulesidibe/yourowneval"
  version "0.0.1"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/soulesidibe/yourowneval/releases/download/v0.0.1/yourowneval-aarch64-apple-darwin.tar.xz"
      sha256 "926d6b8121c784cf803e29921e5f4cf9a21a673a534d0d4fbf5d37e9c5cd3baa"
    end
    if Hardware::CPU.intel?
      url "https://github.com/soulesidibe/yourowneval/releases/download/v0.0.1/yourowneval-x86_64-apple-darwin.tar.xz"
      sha256 "f7eb1f1237cfcd68553cd1ec37796d115c29c38738a6707cca313f7b1343a385"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/soulesidibe/yourowneval/releases/download/v0.0.1/yourowneval-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "a2782f65904c88463066978d4c5a601801cc3e83be03a80f3ccae2abf9811c06"
    end
    if Hardware::CPU.intel?
      url "https://github.com/soulesidibe/yourowneval/releases/download/v0.0.1/yourowneval-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "11de82a388580eac3e8f8380085dd2840a38b8089abc7acf1f5b3d9dee054893"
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
