{
  description = "top level nix flake";

  # inputs is an attribute set
  inputs = {
    # Copy git submodules into the flake too (pkgs/criticality-boot-theme,
    # pkgs/criticality-shell, home/dylan/programs/firefox/theme). Nix leaves
    # them out by default, so they'd be empty folders.
    self.submodules = true;

    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Caelestia's dotfiles repo: the Hyprland config the shell expects.
    # The shell repo above doesn't ship it, so it's linked in
    # home/dylan/programs/caelestia. Update together with caelestia-shell.
    caelestia-dots = {
      url = "github:caelestia-dots/caelestia";
      flake = false;
    };

    # Every VS Code Marketplace / Open VSX extension as a package, for the
    # ones nixpkgs' vscode-extensions doesn't have (home/dylan/programs/vscode.nix).
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # For Star Citizen
    nix-gaming.url = "github:fufexan/nix-gaming";
    nix-citizen = {
      url = "github:LovingMelody/nix-citizen";
      inputs.nix-gaming.follows = "nix-gaming";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      lib = nixpkgs.lib;

      # The values someone else would change (user, git identity, where the
      # checkout lives, time zone, locale): see settings.json and the README.
      # Every NixOS and home-manager module gets them as `settings`.
      settings = builtins.fromJSON (builtins.readFile ./settings.json);

      hmModule =
        { host, ... }:
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";

          home-manager.extraSpecialArgs = {
            inherit host inputs settings;
          };
          home-manager.users.${settings.user.name} = import ./home/dylan;
        };

      # Each folder hosts/<name> is built as nixosConfigurations.<name> with
      # that hostname. Every host gets the base role; hosts pick the others.
      mkHost =
        name:
        lib.nixosSystem {
          inherit system;

          specialArgs = {
            inherit inputs settings;
            host = name;
          };

          modules = [
            ./hosts/${name}
            ./nixos/roles/base.nix
            { networking.hostName = name; }
            home-manager.nixosModules.home-manager
            hmModule
          ];
        };
    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      # one per folder in hosts/
      nixosConfigurations = lib.genAttrs (lib.attrNames (
        lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./hosts)
      )) mkHost;
    };
}
