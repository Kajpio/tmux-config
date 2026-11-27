#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYMLINK=false
INSTALL_DEPS=false

for arg in "$@"; do
  case "$arg" in
    --symlink) SYMLINK=true ;;
    --install-deps) INSTALL_DEPS=true ;;
    -h|--help)
      cat << 'USAGE'
Usage: bash install.sh [OPTIONS]

Installs ~/.tmux.conf, ~/.tmux/cheatsheet.sh, TPM, and all tmux plugins.

Options:
  --symlink       Symlink files from this directory instead of copying them
  --install-deps  Attempt to install missing system dependencies (tmux, git, fzf, zsh)
  -h, --help      Show this help message
USAGE
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

install_system_deps() {
  local missing=()
  for cmd in git tmux fzf zsh; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
  done
  [ ${#missing[@]} -eq 0 ] && return 0

  echo "Installing missing packages: ${missing[*]}"
  if command -v apt-get >/dev/null 2>&1; then
    local sudo_cmd=""
    [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1 && sudo_cmd="sudo"
    $sudo_cmd apt-get update && $sudo_cmd apt-get install -y "${missing[@]}"
  elif command -v dnf >/dev/null 2>&1; then
    local sudo_cmd=""
    [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1 && sudo_cmd="sudo"
    $sudo_cmd dnf install -y "${missing[@]}"
  elif command -v pacman >/dev/null 2>&1; then
    local sudo_cmd=""
    [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1 && sudo_cmd="sudo"
    $sudo_cmd pacman -Sy --noconfirm "${missing[@]}"
  elif command -v brew >/dev/null 2>&1; then
    brew install "${missing[@]}"
  else
    echo "No supported package manager found (apt-get, dnf, pacman, brew). Install manually: ${missing[*]}" >&2
    return 1
  fi
}

if [ "$INSTALL_DEPS" = true ]; then
  install_system_deps
fi

for req in git tmux; do
  if ! command -v "$req" >/dev/null 2>&1; then
    echo "Error: '$req' is required but not installed. Re-run with --install-deps or install it manually." >&2
    exit 1
  fi
done

backup_if_needed() {
  local target="$1"
  local source="$2"
  if [ -L "$target" ]; then
    rm -f "$target"
  elif [ -e "$target" ]; then
    if ! cmp -s "$target" "$source"; then
      local backup="${target}.bak.$(date +%Y%m%d%H%M%S)"
      echo "Backing up existing $target -> $backup"
      mv "$target" "$backup"
    fi
  fi
}

mkdir -p "$HOME/.tmux/plugins"

backup_if_needed "$HOME/.tmux.conf" "$SCRIPT_DIR/.tmux.conf"
backup_if_needed "$HOME/.tmux/cheatsheet.sh" "$SCRIPT_DIR/cheatsheet.sh"

if [ "$SYMLINK" = true ]; then
  ln -sf "$SCRIPT_DIR/.tmux.conf" "$HOME/.tmux.conf"
  ln -sf "$SCRIPT_DIR/cheatsheet.sh" "$HOME/.tmux/cheatsheet.sh"
  echo "Symlinked ~/.tmux.conf and ~/.tmux/cheatsheet.sh"
else
  cp "$SCRIPT_DIR/.tmux.conf" "$HOME/.tmux.conf"
  cp "$SCRIPT_DIR/cheatsheet.sh" "$HOME/.tmux/cheatsheet.sh"
  echo "Copied ~/.tmux.conf and ~/.tmux/cheatsheet.sh"
fi
chmod +x "$HOME/.tmux/cheatsheet.sh"

TPM_DIR="$HOME/.tmux/plugins/tpm"
if [ -d "$TPM_DIR/.git" ]; then
  echo "TPM already installed at $TPM_DIR; updating..."
  git -C "$TPM_DIR" pull --ff-only || true
else
  echo "Cloning TPM into $TPM_DIR..."
  git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
fi

if tmux info >/dev/null 2>&1; then
  tmux source-file "$HOME/.tmux.conf" || true
fi

echo "Installing tmux plugins via TPM..."
"$TPM_DIR/bin/install_plugins"

if tmux info >/dev/null 2>&1; then
  tmux source-file "$HOME/.tmux.conf" || true
  echo "Reloaded running tmux server."
fi

echo ""
echo "Done! Installed:"
echo "  - $HOME/.tmux.conf"
echo "  - $HOME/.tmux/cheatsheet.sh"
echo "  - Plugins in $HOME/.tmux/plugins/ (tpm, catppuccin/tmux#v2.1.2, tmux-resurrect, tmux-continuum, tmux-fzf)"

for opt in zsh fzf; do
  if ! command -v "$opt" >/dev/null 2>&1 && [ ! -x "$HOME/.fzf/bin/$opt" ]; then
    echo "Note: optional tool '$opt' was not found on PATH (used by default-shell/popups/tmux-fzf)."
  fi
done
