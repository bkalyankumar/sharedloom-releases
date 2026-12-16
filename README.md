# Sharedloom releases

Downloads for [Sharedloom](https://sharedloom.com): a free app that keeps your project's context in plain files on your computer, so Claude Code, Codex and other AI agents pick up where the last one left off.

This repository holds the installers, the install script, the [changelog](CHANGELOG.md) and the issue tracker. The source code is kept in a separate repository.

## Download

Get the newest version from [sharedloom.com/download](https://sharedloom.com/download) or the [latest release](https://github.com/bkalyankumar/sharedloom-releases/releases/latest).

| Computer | File |
|---|---|
| Mac (Apple Silicon and Intel) | `Sharedloom-macos.dmg` |
| Windows 10 and 11 | `Sharedloom-windows-setup.exe` (or `Sharedloom-windows.msi` for IT) |
| Linux (x86_64) | `Sharedloom-linux.AppImage` or `Sharedloom-linux.deb` |
| Command line only | `sharedloom-cli-*.tar.gz` / `.zip` |

Or, on Mac and Linux, from a terminal:

```sh
curl -fsSL https://sharedloom.com/install.sh | sh
```

Every release lists checksums in `SHA256SUMS-macos.txt`, `SHA256SUMS-windows.txt` and `SHA256SUMS-linux.txt`. The install script checks them for you.

## First open

**Mac.** The app is not notarized by Apple yet. The first time you open it, macOS blocks it: click **Done**, open **System Settings → Privacy & Security**, click **Open Anyway** and enter your password. You only do this once. The terminal install skips this step.

**Windows.** If you see "Windows protected your PC", click **More info**, then **Run anyway**.

**Linux.** Make the AppImage executable (`chmod +x Sharedloom-linux.AppImage`). On Ubuntu 22.04 and later, run `sudo apt install libfuse2` if it does not start.

Then, in the app, choose **Settings → Command line → Install command line tool** so your agents can use Sharedloom.

## Report a problem

[Open an issue](https://github.com/bkalyankumar/sharedloom-releases/issues/new/choose). Say which computer and version you use, and what you expected. Leave out keys, passwords and private project content. Security problems go to support@quantumleapit.in instead.
