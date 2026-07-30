# dotfiles

macOS system configuration using [Determinate Nix](https://determinate.systems), [nix-darwin](https://github.com/nix-darwin/nix-darwin), and [home-manager](https://github.com/nix-community/home-manager).

## What's included

### System services

| Service | Purpose |
|---------|---------|
| [yabai](https://github.com/koekeishiya/yabai) | Tiling window manager (BSP layout, 6px gaps) |
| [skhd](https://github.com/koekeishiya/skhd) | Hotkey daemon wired to yabai |

### CLI tools (via Nix)

| Tool | Purpose |
|------|---------|
| vim | Editor (default `$EDITOR`) |
| git | Version control |
| [bat](https://github.com/sharkdp/bat) | `cat` replacement (aliased as `cat`) |
| [autojump](https://github.com/wting/autojump) | `j <dir>` directory jumping |
| tree / `tre` | Directory tree (gitignore-aware, colour-on) |
| htop | Process viewer |
| ngrok | Localhost tunnels |
| mise | Dev tool version manager |

### Dev tools (via [mise](https://mise.jdx.dev))

| Tool | Version |
|------|---------|
| Node.js | LTS |
| Bun | latest |
| Python | 3.11 |
| GitHub CLI (`gh`) | latest |
| Google Cloud SDK (`gcloud`) | latest |
| Supabase CLI | latest |

### App configs (symlinked into `~/.config`)

| App | Config file |
|-----|------------|
| [Ghostty](https://ghostty.org) | `config/ghostty/config` — Catppuccin Frappe theme, Mononoki Nerd Font, blurred background |
| [Karabiner-Elements](https://karabiner-elements.pqrs.org) | `config/karabiner/karabiner.json` |
| GitHub CLI | `config/gh-config.yml` |
| yabai | `config/yabai/yabairc` |
| skhd | `config/skhd/skhdrc` |
| mise | `config/mise/config.toml` |

### Fonts

- Mononoki Nerd Font (used by Ghostty)

### Shell

- zsh with custom prompt (`promptrc`)
- Touch ID enabled for `sudo`
- Machine-local secrets loaded from `~/.zshrc.local` (not tracked)

#### Key aliases

| Alias | Command |
|-------|---------|
| `nixr` | Rebuild and switch nix config |
| `yabair` | Restart yabai |
| `gs` | `git status -s` |
| `cat` | `bat --paging=never` |
| `tre` | `tree -C --gitignore --dirsfirst` |
| `lsl` | `ls -l` |
| `..` | `cd ..` |

### Window manager keybindings (skhd + yabai)

| Shortcut | Action |
|----------|--------|
| `alt + h/j/k/l` | Focus window (falls through to next display at edge) |
| `shift + alt + h/j/k/l` | Swap/move window (falls through to next display at edge) |
| `ctrl + shift + h/l` | Move window to previous/next virtual desktop |
| `ctrl + alt + h/l` | Focus previous/next virtual desktop |
| `ctrl + mouse back/forward` | Focus previous/next virtual desktop |
| `alt + cmd + h/j/k/l` | Resize window |
| `shift + alt + f` | Toggle float (centers window) |
| `alt + cmd + return` | Toggle fullscreen zoom |

---

## Clean install

### 1. Install Determinate Nix

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Restart your terminal when done.

### 2. Clone this repo

```bash
nix run nixpkgs#git -- clone https://github.com/julian/dotfiles.git ~/dotfiles
```

> `nix run nixpkgs#git` lets you use git before nix-darwin is set up.

### 3. Apply the configuration

```bash
cd ~/dotfiles
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .#Julians-MacBook-Pro
```

This installs all system packages, enables yabai/skhd, symlinks all configs, and runs `mise install` to provision dev tools.

Restart your terminal when done.

### 4. Authenticate with GitHub

```bash
gh auth login
```

### 5. (Optional) Machine-local secrets

Create `~/.zshrc.local` for anything that shouldn't be tracked in git (API keys, work-specific env vars, etc.):

```bash
touch ~/.zshrc.local
```

---

## Updating

After editing any `.nix` file, apply the changes with:

```bash
nixr
# expands to: sudo darwin-rebuild switch --flake ~/dotfiles#Julians-MacBook-Pro
```

### Update managed packages

To update the Nix packages pinned in `flake.lock`, refresh the flake inputs and
then rebuild:

```bash
cd ~/dotfiles
nix flake update
nixr
```

To update the tools installed by mise (including entries pinned to `latest`),
run:

```bash
mise upgrade
```

## Adding packages

Add packages to `environment.systemPackages` in `flake.nix`, then run `nixr`.

Search for packages at [search.nixos.org](https://search.nixos.org/packages).

## Adding dev tools

Add entries under `[tools]` in `config/mise/config.toml`, then run:

```bash
mise install
```
