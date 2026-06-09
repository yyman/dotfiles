#!/bin/sh

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
LOCAL_FILE="$SCRIPT_DIR/local.nix"
TIMESTAMP=$(date "+%Y%m%d-%H%M%S")
TEMP_DIR=""

cleanup() {
  if [ -n "$TEMP_DIR" ] && [ -d "$TEMP_DIR" ]; then
    rm -rf "$TEMP_DIR"
  fi
}

trap cleanup EXIT HUP INT TERM

download() {
  url=$1
  output=$2

  curl --proto '=https' --tlsv1.2 --fail --silent --show-error --location \
    "$url" --output "$output"
}

if [ "$(uname -s)" != "Darwin" ]; then
  echo "This bootstrap script supports macOS only." >&2
  exit 1
fi

if [ "$(uname -m)" != "arm64" ]; then
  echo "This bootstrap script supports Apple Silicon Macs only." >&2
  exit 1
fi

if ! xcode-select -p >/dev/null 2>&1; then
  echo "Starting Xcode Command Line Tools installation."
  xcode-select --install
  echo "Run this script again after the installation finishes."
  exit 0
fi

if [ ! -f "$LOCAL_FILE" ]; then
  umask 077
  cp "$SCRIPT_DIR/local.example.nix" "$LOCAL_FILE"
  chmod 600 "$LOCAL_FILE"
  echo "Created $LOCAL_FILE."
  echo "Edit its placeholder values, then run this script again."
  exit 0
fi

if [ -L "$LOCAL_FILE" ]; then
  echo "$LOCAL_FILE must not be a symbolic link." >&2
  exit 1
fi

chmod 600 "$LOCAL_FILE"

if grep -Eq "your-macos-username|your-mac-hostname|Your Name|you@example.com" "$LOCAL_FILE"; then
  echo "Replace every placeholder in $LOCAL_FILE before continuing." >&2
  exit 1
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "Installing Homebrew."
  TEMP_DIR=$(mktemp -d)
  download \
    "https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh" \
    "$TEMP_DIR/homebrew-install.sh"
  /bin/bash "$TEMP_DIR/homebrew-install.sh"
  rm -rf "$TEMP_DIR"
  TEMP_DIR=""
fi

eval "$(/opt/homebrew/bin/brew shellenv)"
brew bundle --file="$SCRIPT_DIR/Brewfile"

if ! command -v nix >/dev/null 2>&1; then
  echo "Installing Nix with Determinate Nix Installer."
  TEMP_DIR=$(mktemp -d)
  download "https://install.determinate.systems/nix" "$TEMP_DIR/nix-install.sh"
  sh "$TEMP_DIR/nix-install.sh" install --determinate
  rm -rf "$TEMP_DIR"
  TEMP_DIR=""
fi

if [ -f /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
  # shellcheck disable=SC1091
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

backup_unmanaged_file() {
  path=$1

  if [ ! -e "$path" ] && [ ! -L "$path" ]; then
    return
  fi

  if [ -L "$path" ]; then
    target=$(readlink "$path")
    case "$target" in
      /nix/store/*) return ;;
    esac
  fi

  backup="${path}.backup-${TIMESTAMP}"
  echo "Backing up $path to $backup"
  mv "$path" "$backup"
}

backup_unmanaged_file "$HOME/.zshrc"
backup_unmanaged_file "$HOME/.vimrc"
backup_unmanaged_file "$HOME/.gitconfig"
backup_unmanaged_file "$HOME/.gitconfig.local"
backup_unmanaged_file "$HOME/Library/Application Support/com.mitchellh.ghostty/config"
backup_unmanaged_file "$HOME/Library/Application Support/Code/User/settings.json"

HOSTNAME=$(sed -n 's/^[[:space:]]*hostname[[:space:]]*=[[:space:]]*"\([^"]*\)";/\1/p' "$LOCAL_FILE")
if [ -z "$HOSTNAME" ]; then
  echo "Could not read hostname from $LOCAL_FILE." >&2
  exit 1
fi

case "$HOSTNAME" in
  *[!A-Za-z0-9._-]*)
    echo "hostname in $LOCAL_FILE contains unsupported characters." >&2
    exit 1
    ;;
esac

sudo nix run --no-write-lock-file github:nix-darwin/nix-darwin#darwin-rebuild -- switch --flake "path:$SCRIPT_DIR#$HOSTNAME"

echo "macOS dotfiles setup completed."
