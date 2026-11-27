# tmux-config

Reproduces this tmux environment (config, cheatsheet, TPM, and plugins) on any Linux/macOS machine.

## Quick Setup (one command)

```bash
curl -fsSL https://raw.githubusercontent.com/Kajpio/tmux-config/main/setup-tmux.sh | bash
```

Or with automatic dependency installation (`tmux`, `git`, `fzf`, `zsh`):

```bash
curl -fsSL https://raw.githubusercontent.com/Kajpio/tmux-config/main/setup-tmux.sh | bash -s -- --install-deps
```

## Repo Setup

```bash
git clone https://github.com/Kajpio/tmux-config.git ~/tmux-config
cd ~/tmux-config
bash install.sh --install-deps
```

Pass `--symlink` to `install.sh` if you want `~/.tmux.conf` and `~/.tmux/cheatsheet.sh` symlinked back to `~/tmux-config`.

## Included

- `.tmux.conf` — `Ctrl+a` prefix, mouse & OSC 52 clipboard, floating popups, Catppuccin Mocha status bar, and TPM plugins:
  - `tmux-plugins/tpm`
  - `catppuccin/tmux#v2.1.2`
  - `tmux-plugins/tmux-resurrect`
  - `tmux-plugins/tmux-continuum`
  - `sainnhe/tmux-fzf`
- `cheatsheet.sh` — popup cheatsheet (`Prefix + ?`)
- `install.sh` — installs files from this directory, clones TPM, and installs all plugins headlessly
- `setup-tmux.sh` — single-file standalone installer (embeds `.tmux.conf` and `cheatsheet.sh`)
