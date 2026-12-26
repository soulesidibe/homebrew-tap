# Homebrew tap for Loop and yourowneval

[Loop](https://github.com/soulesidibe/Loop) runs one coding agent per issue in its own workspace. Loop verifies the result itself and delivers only what passes.

[yourowneval](https://github.com/soulesidibe/yourowneval) reads your Claude Code logs on your computer and shows which rules of your `CLAUDE.md` Claude broke.

## Install yourowneval

```sh
brew install soulesidibe/tap/yourowneval
```

To upgrade it, run `brew upgrade yourowneval`.

## Install Loop

```sh
brew install soulesidibe/tap/loop
```

Use the full name `soulesidibe/tap/loop`. A cask named `loop` exists in Homebrew, and the bare name may pick it.

The formula installs the release archive for your platform, which carries its own Java runtime. You need no Java installed, and Loop leaves your own `JAVA_HOME` alone.

The formula refuses Intel Macs. Homebrew no longer supports them, and the older Homebrew they keep misreads the version of the Intel archive. On an Intel Mac, use the one line installer from the [Loop README](https://github.com/soulesidibe/Loop#readme).

## Upgrade Loop

Stop running work with `loop stop` first, then:

```sh
brew upgrade soulesidibe/tap/loop
```

A run's agents call the launcher through its versioned Cellar path, which the upgrade's cleanup deletes.

## Updates

The `bump` workflow checks for a new release of Loop and of yourowneval every day. It checks each archive against the checksums of the release and its build provenance attestation, then commits the new `url` and `sha256` values.
