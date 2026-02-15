# Editor Installers

This repository provides two `bash` installers:

```bash
curl -fsSL https://editor.keyesindustries.com | bash
```

```bash
curl -fsSL https://dotfiles.keyesindustries.com | bash
```

## `install.sh` (Neovim only)

Intended for:

```bash
curl -fsSL https://editor.keyesindustries.com | bash
```

This script:

- Detects macOS/Linux and architecture (`x86_64`, `arm64`)
- Resolves the latest Neovim release tag from GitHub
- Downloads and installs the matching Neovim tarball into `~/.local/opt/nvim/<tag>`
- Symlinks `nvim`, `vim`, and `vi` to `~/.local/bin/`
- Pulls `shared/.config/nvim` from `https://github.com/tylerkeyes/dotfiles`
- Installs config to `~/.config/nvim` (backs up existing config first)

## `install-dotfiles.sh` (Shared dotfiles via stow)

Intended for:

```bash
curl -fsSL https://dotfiles.keyesindustries.com | bash
```

This script:

- Requires `git` and GNU `stow` to already be installed
- Clones or updates `https://github.com/tylerkeyes/dotfiles` at `~/dotfiles`
- Runs `stow -R --target="$HOME" shared`
- Leaves other packages (`work`, `personal`) for manual setup

Manual examples after install:

```bash
cd ~/dotfiles
stow -R --target="$HOME" work
stow -R --target="$HOME" personal
```

## Local tests

```bash
bash install.sh
bash install-dotfiles.sh
```

## Hosting for `curl ... | bash`

Host the raw contents of each script on separate domains:

- `https://editor.keyesindustries.com` -> `install.sh`
- `https://dotfiles.keyesindustries.com` -> `install-dotfiles.sh`

If you prefer path-based hosting:

```bash
curl -fsSL https://editor.keyesindustries.com/install.sh | bash
curl -fsSL https://dotfiles.keyesindustries.com/install-dotfiles.sh | bash
```

### HTTP requirements

- Serve over HTTPS
- Return `200 OK`
- Return the script body directly (no HTML wrapper)

### Example nginx route

```nginx
server {
  listen 443 ssl;
  server_name editor.keyesindustries.com;

  location = / {
    default_type text/plain;
    alias /var/www/editor-installer/install.sh;
  }
}

server {
  listen 443 ssl;
  server_name dotfiles.keyesindustries.com;

  location = / {
    default_type text/plain;
    alias /var/www/editor-installer/install-dotfiles.sh;
  }
}
```

## Notes

- If `~/.local/bin` is not on `PATH`, the neovim installer prints the exact export line to add.
- Re-running `install.sh` is safe; it updates Neovim and replaces `~/.config/nvim` after creating a timestamped backup.
- Re-running `install-dotfiles.sh` is safe when `~/dotfiles` can fast-forward cleanly.
