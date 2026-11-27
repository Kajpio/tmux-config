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
