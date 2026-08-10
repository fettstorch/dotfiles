# Dotfiles

Julian's macOS dotfiles, managed with nix-darwin and home-manager.

## Useful aliases

- `nixr` — rebuild and switch the nix configuration (`sudo darwin-rebuild switch --flake ~/dotfiles#Julians-MacBook-Pro`)
- `yabair` — restart yabai (`launchctl stop org.nixos.yabai && launchctl start org.nixos.yabai`)

After making changes to `flake.nix`, tell the user to run `nixr` to apply them.

## Structure

- `flake.nix` — system packages, fonts, services, and home-manager configuration
- `zshrc` — shell config and aliases
- `config/` — symlinked app configs (nvim, ghostty, karabiner, yabai, skhd, mise, gh)
- `config/nvim/` — Neovim config in Lua. Entry point `init.lua`; editor modules under `lua/config/`; one plugin spec per file under `lua/plugins/`, managed by `lazy.nvim` and pinned in `lazy-lock.json`
  - Leader is `,`. Neovim gets macOS Cmd shortcuts via a bridge: `config/ghostty/config` maps Cmd combos to kitty-protocol `csi:` sequences, which Neovim decodes as `<D-...>` maps (e.g. `cmd+b` → `<D-b>` → go to definition). Editing those requires reloading Ghostty (`cmd+shift+,`).
