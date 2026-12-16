#!/bin/sh
# Install Sharedloom from a terminal on macOS or Linux:
#
#   curl -fsSL https://sharedloom.com/install.sh | sh
#
# macOS: installs the Sharedloom app in Applications and the `sharedloom` command.
# Linux: installs the `sharedloom` command. Get the desktop app from https://sharedloom.com/download.
# Windows: use the installer from https://sharedloom.com/download.
#
# Every download is checked against the release's SHA256SUMS file before anything is installed.
# Set SHAREDLOOM_VERSION=v0.1.0 to install a specific release instead of the newest one.
set -eu

repo="bkalyankumar/sharedloom-releases"
version="${SHAREDLOOM_VERSION:-latest}"
if [ "$version" = latest ]; then
  base="https://github.com/$repo/releases/latest/download"
else
  base="https://github.com/$repo/releases/download/$version"
fi
base="${SHAREDLOOM_DOWNLOAD_BASE:-$base}"  # for testing against a local copy
bin_dir="$HOME/.local/share/sharedloom/bin"
mark="# Added by the Sharedloom app"

say() { printf '%s\n' "$*"; }
fail() { say "Sharedloom: $*" >&2; exit 1; }

case "$(uname -s)" in
  Darwin) os=macos ;;
  Linux) os=linux ;;
  *) fail "this script supports macOS and Linux. On Windows, use the installer from https://sharedloom.com/download." ;;
esac
if [ "$os" = linux ] && [ "$(uname -m)" != x86_64 ]; then
  fail "only 64-bit Intel/AMD Linux (x86_64) is built for now."
fi
command -v curl >/dev/null || fail "curl is needed."
command -v tar >/dev/null || fail "tar is needed."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

fetch() { curl -fsSL --retry 3 -o "$tmp/$1" "$base/$1" || fail "could not download $base/$1"; }

check() {
  want=$(awk -v f="$1" '{ name = $2; sub(/^\*/, "", name); if (name == f) print $1 }' "$tmp/SHA256SUMS-$os.txt")
  [ -n "$want" ] || fail "$1 is not listed in SHA256SUMS-$os.txt"
  if command -v sha256sum >/dev/null; then
    got=$(sha256sum "$tmp/$1" | awk '{print $1}')
  else
    got=$(shasum -a 256 "$tmp/$1" | awk '{print $1}')
  fi
  [ "$want" = "$got" ] || fail "$1 does not match its checksum. Nothing was installed."
}

say "Downloading Sharedloom ($version) for $os…"
fetch "SHA256SUMS-$os.txt"

mkdir -p "$bin_dir"
if [ "$os" = macos ]; then
  fetch Sharedloom-macos.app.tar.gz
  check Sharedloom-macos.app.tar.gz
  tar -xzf "$tmp/Sharedloom-macos.app.tar.gz" -C "$tmp"
  apps=/Applications
  [ -w "$apps" ] || { apps="$HOME/Applications"; mkdir -p "$apps"; }
  if [ -d "$apps/Sharedloom.app" ]; then
    osascript -e 'quit app "Sharedloom"' >/dev/null 2>&1 || true
    rm -rf "$apps/Sharedloom.app"
  fi
  mv "$tmp/Sharedloom.app" "$apps/Sharedloom.app"
  for tool in sharedloom sharedloom-hook; do
    cp "$apps/Sharedloom.app/Contents/MacOS/$tool" "$bin_dir/$tool.new"
    chmod 755 "$bin_dir/$tool.new"
    mv "$bin_dir/$tool.new" "$bin_dir/$tool"
  done
  say "Installed the app in $apps/Sharedloom.app"
  profiles=".zprofile .bash_profile"
else
  fetch sharedloom-cli-linux-x86_64.tar.gz
  check sharedloom-cli-linux-x86_64.tar.gz
  mkdir -p "$tmp/cli"
  tar -xzf "$tmp/sharedloom-cli-linux-x86_64.tar.gz" -C "$tmp/cli"
  for tool in sharedloom sharedloom-hook; do
    cp "$tmp/cli/$tool" "$bin_dir/$tool.new"
    chmod 755 "$bin_dir/$tool.new"
    mv "$bin_dir/$tool.new" "$bin_dir/$tool"
  done
  profiles=".profile"
fi
say "Installed the sharedloom command in $bin_dir"

# Put the command on PATH for new terminals, once, the same way the app does.
for name in $profiles; do
  file="$HOME/$name"
  if [ "$name" = .bash_profile ] && [ ! -f "$file" ]; then continue; fi
  if [ -f "$file" ] && grep -qF "$mark" "$file"; then continue; fi
  printf '\n%s\nexport PATH="$HOME/.local/share/sharedloom/bin:$PATH"\n' "$mark" >> "$file"
done

say ""
say "Done. Open a new terminal window and run: sharedloom --version"
if [ "$os" = macos ]; then
  say "Open Sharedloom from your Applications folder."
else
  say "For the desktop app, download the AppImage or .deb from https://sharedloom.com/download"
fi
