#!/usr/bin/env bash
set -euo pipefail

# Standalone single-file installer for tmux + TPM + plugins.
# Can be downloaded anywhere and run directly:
#   bash setup-tmux.sh [--install-deps]

INSTALL_DEPS=false
for arg in "$@"; do
  case "$arg" in
    --install-deps) INSTALL_DEPS=true ;;
    -h|--help)
      echo "Usage: bash setup-tmux.sh [--install-deps]"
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

mkdir -p "$HOME/.tmux/plugins"

if [ -e "$HOME/.tmux.conf" ] && [ ! -L "$HOME/.tmux.conf" ]; then
  cp "$HOME/.tmux.conf" "$HOME/.tmux.conf.bak.$(date +%Y%m%d%H%M%S)"
  echo "Backed up existing ~/.tmux.conf"
elif [ -L "$HOME/.tmux.conf" ]; then
  rm -f "$HOME/.tmux.conf"
fi

cat << 'TMUX_CONF_EOF' > "$HOME/.tmux.conf"
# --- Prefix ---
unbind C-b
set -g prefix C-a
bind C-a send-prefix

# --- Speed & Core Ergonomics ---
set -sg escape-time 0                 # No delay on Esc (essential for vim/zsh)
set -g history-limit 50000            # Large scrollback buffer
set -g mouse on                       # Click panes, drag borders, trackpad scroll
set -g set-clipboard on               # Copy selections to system clipboard (OSC 52)
set -g focus-events on                # Better integration with vim/neovim/editors
set -g base-index 1                   # Start window numbering at 1
setw -g pane-base-index 1             # Start pane numbering at 1
set -g renumber-windows on            # Close gaps when a window is closed

# True color support
set -g default-terminal "tmux-256color"
set -as terminal-features ",xterm-256color:RGB"

# Use zsh inside tmux if installed
if "test -x /usr/bin/zsh" {
    set -g default-shell /usr/bin/zsh
}

# Reload config with Prefix + r
bind r source-file ~/.tmux.conf \; display-message "tmux.conf reloaded!"

# Toggle mouse mode on/off with Prefix + m
bind m set -g mouse \; display-message "Mouse: #{?mouse,ON,OFF}"

# Show custom keybinding cheatsheet with Prefix + ?
bind ? display-popup -w 80 -h 80% -E "sh ~/.tmux/cheatsheet.sh"

# --- Window & Pane Management ---
# Split panes using \ and - (in current directory)
bind \\ split-window -h -c "#{pane_current_path}"
bind - split-window -v -c "#{pane_current_path}"

# New window in current directory
bind c new-window -c "#{pane_current_path}"

# Switch windows with Shift + Left/Right (no prefix)
bind -n S-Left previous-window
bind -n S-Right next-window

# Switch panes with Ctrl + Shift + Arrows (no prefix)
bind -n C-S-Left select-pane -L
bind -n C-S-Right select-pane -R
bind -n C-S-Up select-pane -U
bind -n C-S-Down select-pane -D

# Close current pane (and window if it's the last pane, no prefix)
bind -n C-w kill-pane

# Scroll up/down with Shift + Up/Down (no prefix)
bind -n S-Up if-shell -F "#{pane_in_mode}" "send-keys -X halfpage-up" "copy-mode -e \; send-keys -X halfpage-up"
bind -n S-Down if-shell -F "#{pane_in_mode}" "send-keys -X halfpage-down"

# --- Floating Popups (tmux 3.2+) ---
# Prefix + p: quick floating shell in current directory
bind p display-popup -d "#{pane_current_path}" -w 80% -h 80% -E "$SHELL"
# Prefix + f: fuzzy-find a file in current directory and open in $EDITOR (or vim)
bind f display-popup -d "#{pane_current_path}" -w 80% -h 80% -E 'sh -c "PATH=\$HOME/.fzf/bin:\$PATH fzf --preview '\''head -n 50 {}'\'' | xargs -r \${EDITOR:-vim}"'

# --- Clean Top Status Bar (fallback when no theme plugin is loaded) ---
set -g status-position top
set -g status-interval 5
set -g status-style "bg=#1e1e2e,fg=#cdd6f4"
set -g status-left "#[bg=#89b4fa,fg=#1e1e2e,bold] #S #[bg=#1e1e2e] "
set -g status-left-length 30
set -g status-right "#[fg=#a6adc8]#{b:pane_current_path} #[fg=#585b70]| #[fg=#89b4fa]%H:%M "
setw -g window-status-format "#[fg=#6c7086] #I:#W "
setw -g window-status-current-format "#[bg=#313244,fg=#cdd6f4,bold] #I:#W "
set -g pane-border-style "fg=#313244"
set -g pane-active-border-style "fg=#89b4fa"

# --- Plugins (TPM) ---
set-environment -g TMUX_PLUGIN_MANAGER_PATH '~/.tmux/plugins/'
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'catppuccin/tmux#v2.1.2'
set -g @plugin 'tmux-plugins/tmux-resurrect'
set -g @plugin 'tmux-plugins/tmux-continuum'
set -g @plugin 'sainnhe/tmux-fzf'

# Catppuccin v2 config
set -g @catppuccin_flavor 'mocha'
set -g @catppuccin_window_status_style 'rounded'
set -g @catppuccin_window_text " #W"
set -g @catppuccin_window_current_text " #W"

# Auto-save & restore sessions across restarts
set -g @continuum-restore 'on'

# Initialize TPM
run '~/.tmux/plugins/tpm/tpm'

# Catppuccin status modules (must come after TPM loads Catppuccin)
set -g status-left ""
set -g status-right "#{E:@catppuccin_status_directory} #{E:@catppuccin_status_session}"
TMUX_CONF_EOF

cat << 'CHEATSHEET_EOF' > "$HOME/.tmux/cheatsheet.sh"
#!/bin/sh
cat << 'EOF' | less -R
  tmux + zsh Cheatsheet (Prefix = Ctrl+a)    [Arrows/Space: scroll, q: close]
  ===========================================================================

  PANES & WINDOWS
    Ctrl+a  \          Split side-by-side (current dir)
    Ctrl+a  -          Split top-and-bottom (current dir)
    Ctrl+a  c          New window (current dir)
    Ctrl+a  ,          Rename current window (tab)
    Shift + Left/Right Previous / Next window (no prefix)
    Ctrl+Shift+Arrows  Switch panes (no prefix)
    Ctrl+a  z          Zoom / unzoom current pane
    Ctrl+w             Close current pane (no prefix)

  SCROLLING
    Shift + Up         Enter copy mode & scroll up half-page
    Shift + Down       Scroll down half-page (exits at bottom)
    q / Esc            Exit copy mode

  POPUPS & FUZZY SEARCH (tmux + zsh)
    Ctrl+a  f          Fuzzy-find file & open in $EDITOR
    Ctrl+a  p          Floating scratch shell
    Ctrl+a  F          tmux-fzf (switch sessions/windows/panes)
    Ctrl+r             Fuzzy-search command history (zsh)
    Ctrl+t             Fuzzy-insert file path (zsh)
    Alt+c              Fuzzy-cd into subdirectory (zsh)
    z <dir> / zi       Smart jump / interactive fzf jump (zoxide)

  OTHER
    Ctrl+a  r          Reload ~/.tmux.conf
    Ctrl+a  m          Toggle mouse mode ON/OFF
    Ctrl+a  ?          Show this cheatsheet
EOF
CHEATSHEET_EOF
chmod +x "$HOME/.tmux/cheatsheet.sh"

TPM_DIR="$HOME/.tmux/plugins/tpm"
if [ -d "$TPM_DIR/.git" ]; then
  git -C "$TPM_DIR" pull --ff-only || true
else
  git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
fi

if tmux info >/dev/null 2>&1; then
  tmux source-file "$HOME/.tmux.conf" || true
fi

"$TPM_DIR/bin/install_plugins"

if tmux info >/dev/null 2>&1; then
  tmux source-file "$HOME/.tmux.conf" || true
fi

echo "tmux setup complete!"
