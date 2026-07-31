# dotfiles

A keyboard-first Apple-silicon macOS development workstation built with
[Determinate Nix](https://determinate.systems),
[nix-darwin](https://github.com/nix-darwin/nix-darwin), and
[home-manager](https://github.com/nix-community/home-manager).

Yabai tiles everyday work windows, skhd and Karabiner provide a consistent
HJKL-based navigation language across text, windows, displays, and Spaces, and
Ghostty, zsh, Vim, and mise provide a compact, project-aware development
environment.

## Contents

- [How the workstation is used](#how-the-workstation-is-used)
- [What manages what](#what-manages-what)
- [Managed software](#managed-software)
- [Notable design choices](#notable-design-choices)
- [Clean install](#clean-install)
- [Personalizing this setup](#personalizing-this-setup)
- [Updating and extending](#updating-and-extending)

## How the workstation is used

The setup favors the keyboard without removing useful mouse controls. Normal
work windows are automatically arranged in a BSP layout with 6px gaps.
Utilities and applications that work better as independent windows—such as
Calculator, Finder, Slack, Music, IntelliJ IDEA, and System Settings—remain
floating and are given sensible default positions.

HJKL is the shared directional vocabulary:

- Karabiner maps `ctrl + h/j/k/l` to arrow keys across macOS while preserving
  modifiers such as Shift and Option for text selection.
- skhd uses HJKL to focus, move, and resize yabai-managed windows.
- Vim uses `ctrl + h/j/k/l` to move between editor splits.
- Space navigation is scoped to the display containing the focused window.
- Holding `alt` while dragging with the mouse moves or resizes windows.

### Window and Space controls

| Shortcut | Action |
|----------|--------|
| `ctrl + h/j/k/l` | Send left/down/up/right arrow keys globally |
| `alt + h/j/k/l` | Focus a window, falling through to the next display at an edge |
| `shift + alt + h/j/k/l` | Swap/move a window, falling through to the next display at an edge |
| Hold `ctrl + tab`, then press `h/l` | Focus the previous/next Space on the active display |
| Hold `ctrl + tab`, then press `shift + h/l` | Move the window to the previous/next Space |
| `ctrl + mouse back/forward` | Focus the previous/next Space |
| `alt + cmd + h/j/k/l` | Resize a window |
| `shift + alt + f` | Toggle floating mode and center the window |
| `alt + cmd + return` | Toggle fullscreen zoom |
| `alt + left-drag` | Move a window with the mouse |
| `alt + right-drag` | Resize a window with the mouse |

## What manages what

The ownership split is intentional: Nix provides a reproducible machine
baseline, while mise handles tools whose versions often vary between projects.

| Layer | Responsibility | Why |
|-------|----------------|-----|
| Nix and nix-darwin | System CLI tools, Ghostty, yabai, skhd, fonts, Touch ID for `sudo`, and the GUI application `PATH` | Reproducible, pinned machine baseline |
| Home Manager | Symlinks shell and application configuration from this repository and provisions mise tools during activation | Keeps the repository as the directly editable source of truth |
| mise | Language runtimes and fast-moving development CLIs | Global defaults can be overridden by a project's `mise.toml` |
| Official Karabiner installer | Karabiner-Elements and its VirtualHID driver | Native Nix packaging currently lags the app and driver versions needed by current macOS releases |
| `~/.zshrc.local` | Secrets and machine- or workplace-specific shell configuration | Untracked escape hatch for settings that do not belong in the repository |

Karabiner is therefore a deliberate exception: Home Manager owns its
configuration symlink, but the application and driver are installed separately.

## Managed software

### System tools and applications via Nix

| Package | Purpose |
|---------|---------|
| vim | Default terminal editor |
| git | Version control |
| [bat](https://github.com/sharkdp/bat) | `cat` replacement, aliased as `cat` |
| [autojump](https://github.com/wting/autojump) | `j <dir>` directory jumping |
| tree | Directory trees; `tre` adds colour, gitignore support, and directory-first sorting |
| htop | Process viewer |
| ngrok | Localhost tunnels |
| mise | Development tool and version manager |
| [Ghostty](https://ghostty.org) (`ghostty-bin`) | Official signed and notarized macOS application bundle, repackaged by nixpkgs |

Nix also installs the Mononoki Nerd Font, enables the
[yabai](https://github.com/koekeishiya/yabai) and
[skhd](https://github.com/koekeishiya/skhd) services, and enables Touch ID for
`sudo`.

### Development tools via mise

These are global defaults. A project-specific `mise.toml` can select different
versions without changing the machine-wide configuration.

| Tool | Default |
|------|---------|
| Node.js | LTS |
| Bun | latest |
| Python | 3.11 |
| GitHub CLI (`gh`) | latest |
| Google Cloud SDK (`gcloud`) | latest |
| Supabase CLI | latest |
| `github:can1357/oh-my-pi` | latest |

### Managed configuration

Home Manager creates out-of-store symlinks so edits in this repository remain
the live configuration rather than being copied into the Nix store.

| Application | Configuration | Installation owner |
|-------------|---------------|--------------------|
| Ghostty | `config/ghostty/config` — Catppuccin Frappe, Mononoki Nerd Font, translucent blurred background | Nix |
| Karabiner-Elements | `config/karabiner/karabiner.json` | Official installer |
| GitHub CLI | `config/gh-config.yml` | mise |
| yabai | `config/yabai/yabairc` and `focus-space.sh` | Nix |
| skhd | `config/skhd/skhdrc` | Nix |
| mise | `config/mise/config.toml` | Nix |
| zsh | `zshrc` and `promptrc` | macOS, configured by Home Manager |
| Vim | `vimrc` | Nix |

### Shell conveniences

The zsh prompt shows the current Git branch and a path relative to the
repository root. Machine-local secrets are loaded from `~/.zshrc.local` when it
exists.

| Alias | Command |
|-------|---------|
| `nixr` | Rebuild and switch the Nix configuration |
| `yabair` | Restart yabai |
| `gs` | `git status -s` |
| `cat` | `bat --paging=never` |
| `tre` | `tree -C --gitignore --dirsfirst` |
| `lsl` | `ls -l` |
| `..` | `cd ..` |

## Notable design choices

- One rebuild installs the machine baseline, enables services, links
  configuration, and provisions the default development tools.
- mise shims are added to the launchd `PATH`, so GUI applications and IDEs use
  the same tool versions as terminal sessions.
- Window management is hybrid rather than dogmatic: work windows tile, while
  utilities and application-specific pop-outs float.
- Out-of-store Home Manager symlinks make the repository the live, editable
  source of truth.
- Nix and mise have separate update cycles: the system baseline is pinned in
  `flake.lock`, while development tools can follow moving channels such as
  `lts` and `latest`.
- `~/.zshrc.local` keeps secrets and machine-specific settings outside version
  control.

## Clean install

This flake currently targets Julian's Apple-silicon Mac. Forks should complete
the changes in [Personalizing this setup](#personalizing-this-setup) before
applying it.

### 1. Install Determinate Nix

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Restart the terminal when installation completes.

### 2. Clone this repository

```bash
nix run nixpkgs#git -- clone https://github.com/julian/dotfiles.git ~/dotfiles
```

`nix run nixpkgs#git` makes Git available before nix-darwin has established the
system profile.

### 3. Apply the configuration

```bash
cd ~/dotfiles
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .#Julians-MacBook-Pro
```

This installs the Nix-managed packages and Ghostty, enables yabai and skhd,
links the managed configuration, and runs `mise install`.

Restart the terminal when activation completes.

> On a machine that already has a manually installed `/Applications/Ghostty.app`,
> macOS may temporarily show it alongside `/Applications/Nix Apps/Ghostty.app`.
> Confirm that the Nix-managed application works before manually removing the
> old copy; activation does not delete it.

### 4. Install Karabiner-Elements separately

Install the current release from the
[Karabiner-Elements website](https://karabiner-elements.pqrs.org). The
application and VirtualHID driver intentionally remain outside Nix because the
native Nix package and nix-darwin service currently lag current macOS support.
Home Manager already provides the tracked configuration at
`~/.config/karabiner/karabiner.json`.

Launch Karabiner, make sure yabai and skhd are running, and complete any macOS
permission or system extension prompts they require.

### 5. Authenticate with GitHub

```bash
gh auth login
```

### 6. Add optional machine-local settings

Create `~/.zshrc.local` for API keys, workplace-specific environment variables,
and anything else that should not be tracked:

```bash
touch ~/.zshrc.local
```

## Personalizing this setup

This is a personal configuration rather than a generic multi-user flake. Before
using it for another machine or account, review:

- `Julians-MacBook-Pro`, the nix-darwin configuration name and `nixr` target.
- The `julian` username and `/Users/julian` paths in `flake.nix`.
- `aarch64-darwin`, if the target is not an Apple-silicon Mac.
- Device identifiers in `config/karabiner/karabiner.json`.
- Application exceptions and preferred window placement in
  `config/yabai/yabairc`.
- Machine-local secrets and workplace configuration, which belong in
  `~/.zshrc.local`.

## Updating and extending

### Apply configuration changes

After changing `flake.nix` or the nix-darwin/Home Manager setup:

```bash
nixr
# sudo darwin-rebuild switch --flake ~/dotfiles#Julians-MacBook-Pro
```

### Update the Nix baseline

Refresh the inputs pinned in `flake.lock`, then rebuild:

```bash
cd ~/dotfiles
nix flake update
nixr
```

### Update mise-managed tools

Upgrade the installed versions selected by entries such as `latest` and `lts`:

```bash
mise upgrade
```

### Add a system package

Add the package to `environment.systemPackages` in `flake.nix`, then run
`nixr`. Packages can be found at
[search.nixos.org](https://search.nixos.org/packages).

### Add a development tool

Add an entry under `[tools]` in `config/mise/config.toml`, then install it:

```bash
mise install
```
