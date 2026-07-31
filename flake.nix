{
  description = "Julian's macOS system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager }:
  let
    configuration = { pkgs, ... }: {
      environment.systemPackages = [
        pkgs.vim
        pkgs.git

        pkgs.autojump
        pkgs.tree
        pkgs.bat
        pkgs.htop
        pkgs.ngrok

        # Official signed and notarized macOS bundle, repackaged by nixpkgs.
        pkgs.ghostty-bin

        pkgs.mise
      ];

      # Determinate Nix manages the daemon itself.
      nix.enable = false;

      fonts.packages = [
        pkgs.nerd-fonts.mononoki
      ];

      # Set Git commit hash for darwin-version.
      system.configurationRevision = self.rev or self.dirtyRev or null;

      # Used for backwards compatibility, please read the changelog before changing.
      # $ darwin-rebuild changelog
      system.stateVersion = 6;

      # The platform the configuration will be used on.
      nixpkgs.hostPlatform = "aarch64-darwin";

      nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (nixpkgs.lib.getName pkg) [
        "ngrok"
      ];

      # Make mise shims visible to GUI apps (e.g. Android Studio's Run button),
      # which inherit PATH from launchd rather than the shell. launchd has no additive
      # PATH, so this mirrors the shell base + prepends the mise shims. Takes effect
      # after a reboot.
      system.activationScripts.postActivation.text = ''
        launchctl config user path "/Users/julian/.local/share/mise/shims:/opt/homebrew/bin:/run/current-system/sw/bin:/usr/local/bin:/System/Cryptexes/App/usr/bin:/usr/bin:/bin:/usr/sbin:/sbin:/Library/Apple/usr/bin"
      '';

      # Enable sudo with Touch ID
      security.pam.services.sudo_local.touchIdAuth = true;

      services.yabai.enable = true;
      services.skhd.enable = true;

      system.primaryUser = "julian";

      users.users.julian = {
        name = "julian";
        home = "/Users/julian";
      };
    };
  in
  {
    darwinConfigurations."Julians-MacBook-Pro" = nix-darwin.lib.darwinSystem {
      modules = [
        configuration
        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.julian = { pkgs, config, lib, ... }: {
            home.stateVersion = "24.11";
            programs.home-manager.enable = true;

            home.file.".hushlogin".text = "";
            home.file.".zshrc".source = config.lib.file.mkOutOfStoreSymlink "/Users/julian/dotfiles/zshrc";
            home.file.".promptrc".source = config.lib.file.mkOutOfStoreSymlink "/Users/julian/dotfiles/promptrc";
            home.file.".vimrc".source = config.lib.file.mkOutOfStoreSymlink "/Users/julian/dotfiles/vimrc";
            home.file.".config/ghostty".source = config.lib.file.mkOutOfStoreSymlink "/Users/julian/dotfiles/config/ghostty";
            home.file.".config/karabiner/karabiner.json".source = config.lib.file.mkOutOfStoreSymlink "/Users/julian/dotfiles/config/karabiner/karabiner.json";
            home.file.".config/gh/config.yml".source = config.lib.file.mkOutOfStoreSymlink "/Users/julian/dotfiles/config/gh-config.yml";
            home.file.".config/yabai/yabairc".source = config.lib.file.mkOutOfStoreSymlink "/Users/julian/dotfiles/config/yabai/yabairc";
            home.file.".config/yabai/focus-space.sh".source = config.lib.file.mkOutOfStoreSymlink "/Users/julian/dotfiles/config/yabai/focus-space.sh";
            home.file.".config/skhd/skhdrc".source = config.lib.file.mkOutOfStoreSymlink "/Users/julian/dotfiles/config/skhd/skhdrc";
            home.file.".config/mise/config.toml".source = config.lib.file.mkOutOfStoreSymlink "/Users/julian/dotfiles/config/mise/config.toml";

            home.activation.miseInstall = lib.hm.dag.entryAfter ["writeBoundary"] ''
              ${pkgs.mise}/bin/mise install
            '';
          };
        }
      ];
    };
  };
}
