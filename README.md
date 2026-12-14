# Homebrew tap for Loop

[Loop](https://github.com/soulesidibe/Loop) is an issue execution harness. It runs one coding agent per issue in its own workspace and delivers the result only when checks it did not write pass.

## Install

```sh
brew install soulesidibe/tap/loop
```

Use the full name `soulesidibe/tap/loop`. A cask named `loop` exists in Homebrew, and the bare name may pick it.

The formula installs the release archive for your platform, which carries its own Java runtime. You need no Java installed, and Loop leaves your own `JAVA_HOME` alone.

The formula refuses Intel Macs. Homebrew no longer supports them, and the older Homebrew they keep misreads the version of the Intel archive. On an Intel Mac, use the one line installer from the [Loop README](https://github.com/soulesidibe/Loop#readme).

## Upgrade

Stop running work with `loop stop` first, then:

```sh
brew upgrade soulesidibe/tap/loop
```

A run's agents call the launcher through its versioned Cellar path, which the upgrade's cleanup deletes.

## Updates

The `bump` workflow checks for a new Loop release every day. It checks each archive against the release's `SHA256SUMS` and its build provenance attestation, then commits the new `url` and `sha256` values.
