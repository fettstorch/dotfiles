# dotfiles

A keyboard-first Apple-silicon macOS development workstation built with
[Determinate Nix](https://determinate.systems),
[nix-darwin](https://github.com/nix-darwin/nix-darwin), and
[home-manager](https://github.com/nix-community/home-manager).

Yabai tiles everyday work windows, skhd and Karabiner provide a consistent
HJKL-based navigation language across text, windows, displays, and Spaces, and
Ghostty, zsh, Neovim, and mise provide a compact, project-aware development
environment.

## Contents

- [How the workstation is used](#how-the-workstation-is-used)
- [What manages what](#what-manages-what)
- [Managed software](#managed-software)
- [Neovim](#neovim)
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
| `alt + h/j/k/l` | Focus a window, choosing the geometrically nearest window when crossing a display edge |
| `shift + alt + h/j/k/l` | Swap/move a window, falling through to the next display at an edge |
| Hold `ctrl + tab`, then press `h/l` | Focus the previous/next Space using macOS's native desktop navigation |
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
| [neovim](https://neovim.io) | Default terminal editor, configured in Lua under `config/nvim` |
| vim | Kept as a minimal fallback (`vim`/`vi` are aliased to `nvim`) |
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
| Ghostty | `config/ghostty/config` — Catppuccin Frappe, Monaspice Argon Nerd Font, translucent blurred background | Nix |
| Karabiner-Elements | `config/karabiner/karabiner.json` | Official installer |
| GitHub CLI | `config/gh-config.yml` | mise |
| yabai | `config/yabai/yabairc`, `focus-window.sh`, and `focus-space.sh` | Nix |
| skhd | `config/skhd/skhdrc` | Nix |
| mise | `config/mise/config.toml` | Nix |
| zsh | `zshrc` and `promptrc` | macOS, configured by Home Manager |
| Neovim | `config/nvim/` (Lua; `lazy-lock.json` pins plugins) | Nix |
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
| `vim`, `vi` | `nvim` |
| `tre` | `tree -C --gitignore --dirsfirst` |
| `lsl` | `ls -l` |
| `..` | `cd ..` |

## Neovim

Neovim is the default editor, configured in Lua under `config/nvim/` and
symlinked live by Home Manager. Plugins are managed by
[lazy.nvim](https://github.com/folke/lazy.nvim) and pinned in
`config/nvim/lazy-lock.json`; the language servers and CLI helpers the plugins
shell out to are installed via Nix (not Mason), so the whole setup is
reproducible. The editor binary itself is `pkgs.neovim` from the flake.

### Layout

```
config/nvim/
  init.lua                 leader keys, then loads the modules below
  lua/config/options.lua   editor options (numbers, indent, winborder, ...)
  lua/config/keymaps.lua   global key mappings
  lua/config/autocmds.lua  autosave-on-focus-loss, file-tree auto-open
  lua/config/transparency.lua  let Ghostty's background show through
  lua/config/lazy.lua      bootstraps lazy.nvim
  lua/plugins/*.lua        one spec file per plugin
```

The leader key is `,` (comma), matching the previous Cursor vim-mode leader.

### Plugins

| Plugin | Purpose |
|--------|---------|
| [lazy.nvim](https://github.com/folke/lazy.nvim) | Plugin manager |
| [catppuccin](https://github.com/catppuccin/nvim) | Frappé colorscheme with a transparent background to match Ghostty |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) (`main`) | Structural syntax highlighting; parsers built by the `tree-sitter` CLI |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | Server configs; servers enabled via `vim.lsp.enable` |
| [blink.cmp](https://github.com/saghen/blink.cmp) | As-you-type completion (LSP + snippets + buffer + path) |
| [friendly-snippets](https://github.com/rafamadriz/friendly-snippets) | Snippet collection for blink |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | Fuzzy finder (files, live grep, LSP symbols/refs) |
| [neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim) | File-hierarchy sidebar |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | In-editor git: sign column, hunks, blame |
| [gitgraph.nvim](https://github.com/isakbm/gitgraph.nvim) | Visual commit graph (branch DAG) |
| [diffview.nvim](https://github.com/sindrets/diffview.nvim) | File/line history, working-tree diffs; also opens commit diffs from the graph |
| [snacks.nvim](https://github.com/folke/snacks.nvim) | `image` (inline image preview) and `lazygit` (git TUI) modules |
| [flash.nvim](https://github.com/folke/flash.nvim) | EasyMotion-style jump-to-anywhere motion |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Format on save with the project's own formatter |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint) | Lint on save with the project's own CLI linter |
| plenary.nvim, nui.nvim, nvim-web-devicons | Shared library / UI / icon dependencies |

### Supporting tools (via Nix)

Installed in `flake.nix` because plugins invoke them as external processes:
`typescript-language-server`, `nixd`, `lua-language-server`, `marksman`,
`kotlin-language-server`, `vue-language-server`, `svelte-language-server`,
`bash-language-server`, `vscode-langservers-extracted` (ESLint) (LSP servers);
`tree-sitter` (parser builder); `ripgrep` and `fd` (Telescope);
`shellcheck` (shell diagnostics);
`imagemagick` (image preview); `lazygit` (git TUI).

### Media files

Opening an image (`.png`/`.jpg`/`.webp`/…) renders it inline via snacks.nvim +
ImageMagick. Opening an audio file (`.mp3`/`.aac`/`.m4a`/`.wav`/`.flac`/`.ogg`/
`.opus`) — including from the file tree — shows a small player and plays it with
macOS `afplay` (`p` replay, `s` stop) instead of dumping binary.

### Formatting & linting (per project)

Format-on-save, auto-fix-on-save, and lint diagnostics all use **each project's
own tool, version, and config** — nothing is imposed globally. Everything is
gated on the tool's config being present and runs the **project-local** binary
(`node_modules/.bin`), so a project without a given tool is untouched.

- **Format on save** ([conform.nvim](https://github.com/stevearc/conform.nvim)):
  web filetypes try `oxfmt` → `prettier` (first with config wins). No config →
  left untouched (no LSP-format fallback).
- **Fix on save** (`lua/config/fixonsave.lua`): `oxlint --fix` and
  `biome check --write` (format + safe lint fixes) run on the saved file, then
  the buffer reloads. ESLint fixes via its LSP (`LspEslintFixAll`).
- **Lint diagnostics** ([nvim-lint](https://github.com/mfussenegger/nvim-lint) +
  ESLint LSP): `oxlint`, `biome`, and ESLint surface remaining issues. ESLint's
  LSP is gated to projects that actually have an ESLint config.

Different projects get their own rulesets automatically. Add a candidate tool in
`lua/plugins/format.lua`, `lua/plugins/lint.lua`, or `lua/config/fixonsave.lua`;
resolution helpers live in `lua/config/project.lua`.

### Keybindings

Leader is `,`. LSP mappings are buffer-local and active only once a language
server attaches. Because Karabiner rewrites `ctrl+h/j/k/l` to arrow keys
globally, split navigation is bound to both.

**Editor & windows**

| Key | Action |
|-----|--------|
| `ctrl+h/j/k/l` (arrows) | Move to the left/lower/upper/right split |
| `,a` / `,s` · `,ctrl-a` / `,ctrl-s` | Resize split: wider / narrower · taller / shorter (sticky: keep tapping to repeat) |
| `ctrl+t` / `ctrl+n` / `ctrl+b` | New tab / next tab / previous tab |
| `Y` | Yank the whole line (linewise) |
| `F10` | Open the current file in the macOS default app |
| `F12` | Run the current file with `bun` |
| `,r` | Restart Neovim (reload the whole config; keeps open files) |
| `,.` / `,m` | Flash jump forward / backward (EasyMotion-style) |

**LSP**

| Key | Action |
|-----|--------|
| `gd` / `gD` | Go to definition / declaration |
| `gr` / `gi` | References / implementation |
| `K` | Hover documentation |
| `,rn` or `shift+F6` | Rename symbol |
| `,ca` or `F6` | Code action |
| `,e` | Show line diagnostic |
| `F2` / `shift+F2` | Next / previous diagnostic |

Resting the cursor on a symbol highlights its other uses in the file.

**Telescope** (`,f` prefix)

| Key | Action |
|-----|--------|
| `,ff` | Find files |
| `,fg` | Live grep (project text) |
| `,fw` | Grep the word under the cursor |
| `,fb` / `,fr` | Open buffers / recent files |
| `,fh` / `,fk` | Help tags / keymaps |
| `,fs` / `,fS` | Document / workspace symbols |
| `,fR` / `,fd` | References picker / diagnostics |

Inside a picker: `ctrl+j`/`ctrl+k` (or arrows) move, `Enter` opens,
`ctrl+v`/`ctrl+x`/`ctrl+t` open in vsplit/split/tab.

**Git** (`,g` prefix)

| Key | Action |
|-----|--------|
| `]c` / `[c` | Next / previous hunk |
| `,gs` / `,gr` / `,gp` | Stage / reset / preview hunk |
| `,gb` / `,gB` | Blame line / toggle inline blame |
| `,gd` | Diff current file against the index |
| `,gg` | Open lazygit (staging, commits, branches, stash, rebase) |
| `,gl` | Open the commit graph |
| `,gh` / `,gH` | File history / whole-repo history (diffview) |
| `,gh` (visual) | History of the selected lines |
| `,gv` / `,gq` | Diff working tree against index / close diffview |

**File tree**

| Key | Action |
|-----|--------|
| `,<Tab>` | Toggle the file tree (sticky: keep tapping `<Tab>` to peek/close) |
| (launch `nvim` with no file) | Auto-opens the tree, focused |

Inside the tree: `j`/`k` move, `Enter` open (expand/collapse dirs), `s`/`S`
open in vsplit/split, `t` new tab, `C` collapse dir, `z` collapse all,
`<BS>` go up a dir, `.` set dir as root, `?` all mappings.

**Completion** (Insert mode)

| Key | Action |
|-----|--------|
| `Tab` | Accept the highlighted suggestion |
| `Up`/`Down` (or `ctrl+k`/`ctrl+j`) | Select previous / next |
| `ctrl+space` | Open menu / toggle docs |
| `ctrl+e` | Dismiss |
| `Enter` | Newline (never hijacked) |

### macOS Cmd shortcuts (bridged)

Terminals don't transmit the Cmd modifier to Neovim by default. To keep the
Cursor/WebStorm muscle memory, `config/ghostty/config` maps each Cmd combo to a
kitty-keyboard-protocol escape sequence (`keybind = cmd+…=csi:…`), which Neovim
decodes as a `<D-…>` mapping. These work only in Ghostty, and **editing them
requires reloading Ghostty** (`cmd+shift+,`, or quit and relaunch — a new window
is not enough).

| Shortcut | Action |
|----------|--------|
| `cmd+b` | Go to definition, or references when already on the definition |
| `cmd+shift+b` | Definition in a split |
| `alt+cmd+b` | Go to implementation |
| `cmd+,` / `cmd+.` | Jump back / forward (jump list) |
| `cmd+p` | Find files |
| `cmd+shift+f` | Live grep |
| `cmd+t` | Workspace symbols |
| `cmd+9` | Commit graph |
| `cmd+s` | Save (write) the current file, then return to Normal mode |

`cmd+t` collides with Ghostty's native **New Tab** menu item (a macOS menu
shortcut that keybinds can't override in Ghostty 1.3.x). `flake.nix` therefore
remaps that menu item away via `NSUserKeyEquivalents`, freeing `cmd+t`.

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

The steps are ordered so they can be executed as written on a Mac where
**nothing is installed yet**—every tool used before nix-darwin takes over is
bootstrapped through `nix run`/`nix shell`. Only macOS permission dialogs require
a human.

### 0. Prerequisites

| Requirement | Detail |
|-------------|--------|
| Apple-silicon Mac | The flake pins `aarch64-darwin`; Intel is unsupported |
| macOS 14 or newer | yabai, skhd, and Karabiner need a current WindowServer |
| Admin account | `sudo` is required by `darwin-rebuild` |
| Network access | Nix downloads the pinned inputs |
| GitHub access | `fettstorch/dotfiles` is **private**—a token or an authenticated `gh` is mandatory |
| Disk space | ~15 GB for the Nix store and development tools |

Xcode Command Line Tools are the only system dependency; the Determinate Nix
installer installs them when they are missing.

### 1. Install Determinate Nix

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install --no-confirm
```

`--no-confirm` makes the installer non-interactive. It adds its shell hooks to
`/etc/zshrc`, so open a new terminal (or `exec zsh -l`) before continuing.

### 2. Authenticate to GitHub and clone this repository

The repository is private, so a plain `git clone` fails on a fresh machine. Use
one throwaway shell that has both `gh` and `git`:

```bash
nix shell nixpkgs#gh nixpkgs#git
gh auth login                 # device flow: browser code, HTTPS, keyring
gh auth setup-git             # lets git reuse the gh credential helper
git clone https://github.com/fettstorch/dotfiles.git ~/dotfiles
exit
```

`nix shell` makes both tools available before nix-darwin has established the
system profile; nothing is installed permanently.

### 3. Apply the configuration

```bash
cd ~/dotfiles
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .#Julians-MacBook-Pro
```

This installs the Nix-managed packages and Ghostty, enables yabai and skhd,
links the managed configuration, and runs `mise install`.

Restart the terminal when activation completes. `nixr` is available from then on.

> The flake attribute `Julians-MacBook-Pro` is a fixed name, not the machine's
> hostname—the command works on any host. Do not rename it to match a new Mac.
>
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

### 5. Grant macOS permissions and set the window prerequisites

Nothing here can be scripted; macOS requires a human click. Without these the
window-management layer silently does nothing.

| App / setting | Where | Needed for |
|---------------|-------|------------|
| yabai | Privacy & Security → Accessibility | Moving and tiling windows |
| skhd | Privacy & Security → Accessibility | Triggering skhd hotkeys |
| skhd | Privacy & Security → Input Monitoring | Reading raw key events |
| Karabiner-Elements | Privacy & Security → Input Monitoring | Remapping `ctrl + h/j/k/l` |
| Karabiner Virtual HID Device | Privacy & Security → allow the system extension, then reboot | Injected key events |
| Desktop & Dock → Mission Control | Disable **Automatically rearrange Spaces based on most recent use** | Stable Space numbers for yabai |
| Desktop & Dock → Mission Control | Disable **When switching to an application, switch to a Space with open windows** | Focus follows the window, not the app |

Then confirm the services run:

```bash
launchctl start org.nixos.yabai
launchctl start org.nixos.skhd
```

### 6. Restore the model API key and editor settings

The repository contains no credentials by design. Almost everything is
re-issued by its provider on a fresh machine, so there is nothing to copy:

| Credential | How it comes back |
|------------|-------------------|
| GitHub (`gh`, git push) | `gh auth login` |
| Google Cloud | `gcloud auth login` / `application-default login` |
| Registry tokens (`~/.npmrc`, Docker) | Re-run `npm login`, `docker login` |
| Work services (Octo, InGameNews, cluster configs) | Issued by the employer; never store them on personal hardware |
| Keychain and 1Password items | Sign in to 1Password |

Only two things come from the backup drive:

| Path | Contents |
|------|----------|
| `~/deepseek-api-key.txt` | The DeepSeek model key used by the agent |
| `~/.config/zed/` | Editor settings and keymaps; no repo behind them |

`~/backup-private.sh` copies exactly these two to
`/Volumes/juliansEx/backup/private`. After restoring, re-apply the mode:

```bash
chmod 600 ~/deepseek-api-key.txt
```

Secrets that only exist in the login keychain or 1Password cannot be copied by
any file backup.

### 7. Verify the installation

```bash
nix --version                        # Determinate Nix
darwin-rebuild --version             # nix-darwin applied
mise doctor                          # runtimes provisioned
node -v && bun -v && python -V
gh auth status
yabai -m query --spaces              # JSON when Accessibility is granted
skhd --version
nvim --headless "+Lazy! sync" +qa    # installs plugins; rerun once if it fails
```

Open a Ghostty window and check that `ctrl + h/j/k/l` sends arrow keys, that a
second window tiles, and that the prompt uses the Mononoki font. Any failure
points at a missing permission from step 5.

### What this does not install

Nix manages the baseline only. These were installed manually and must be
reinstalled by hand: 1Password, Bitwarden, Arc, Zen, Chrome, Firefox, Slack,
Discord, Telegram, Dropbox, Figma, Cursor, VS Code, Zed, JetBrains Toolbox,
Xcode, OrbStack, Ollama, OBS, Blender, GIMP, Aseprite, Steam, and the App Store
apps. Karabiner-Elements is covered in step 4.

## Personalizing this setup

This is a personal configuration rather than a generic multi-user flake. Before
using it for another machine or account, review:

- `Julians-MacBook-Pro`, the nix-darwin configuration name and `nixr` target.
- The `fettstorch` username and `/Users/fettstorch` paths in `flake.nix`.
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
