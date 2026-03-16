# dotfiles

macOS system configuration using [Determinate Nix](https://determinate.systems), [nix-darwin](https://github.com/nix-darwin/nix-darwin), and [home-manager](https://github.com/nix-community/home-manager).

## Clean install

### 1. Install Determinate Nix

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Restart your terminal when done.

### 2. Clone this repo

```bash
mkdir -p ~/Developer
nix run nixpkgs#git -- clone https://github.com/julian/dotfiles.git ~/dotfiles
```

> `nix run nixpkgs#git` lets you use git before nix-darwin is set up.

### 3. Apply the configuration

```bash
cd ~/dotfiles
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .#Julians-MacBook-Pro
```

Restart your terminal when done.

### 4. Authenticate with GitHub

```bash
gh auth login
```

## Updating

After editing any `.nix` file, apply the changes with:

```bash
darwin-rebuild switch --flake ~/dotfiles#Julians-MacBook-Pro
```

## Adding packages

Add packages to `environment.systemPackages` in `flake.nix`, then run the update command above.

Search for packages at [search.nixos.org](https://search.nixos.org/packages).
