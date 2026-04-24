# Dotfiles

Julian's macOS dotfiles, managed with nix-darwin and home-manager.

## Useful aliases

- `nixr` — rebuild and switch the nix configuration (`sudo darwin-rebuild switch --flake ~/dotfiles#Julians-MacBook-Pro`)
- `yabair` — restart yabai (`launchctl stop org.nixos.yabai && launchctl start org.nixos.yabai`)

After making changes to `flake.nix`, tell the user to run `nixr` to apply them.

## Structure

- `flake.nix` — system packages, fonts, services, and home-manager configuration
- `zshrc` — shell config and aliases
- `config/` — symlinked app configs (ghostty, karabiner, yabai, skhd, mise, gh)
