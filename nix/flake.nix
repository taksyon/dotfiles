# nix/flake.nix
{
  description = "top level nix flake";

  # inputs is an attribute set
  inputs = {
    # Copy git submodules into the flake too (pkgs/criticality-boot-theme,
    # pkgs/criticality-shell, home/main-user/programs/firefox/theme). Nix leaves
    # them out by default, so they'd be empty folders.
    self.submodules = true;

    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Only for the Caelestia CLI it pins (inputs.caelestia-cli), which themes
    # GTK, Qt and terminals (home/main-user/programs/caelestia). Its shell isn't
    # used: criticality-shell is the desktop shell.
    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Every VS Code Marketplace / Open VSX extension as a package, for the
    # ones nixpkgs' vscode-extensions doesn't have (home/main-user/programs/vscode.nix).
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Zen Browser, which nixpkgs doesn't package: the community flake's
    # build of the upstream releases (home/main-user/programs/zen-browser.nix).
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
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

      # Who gets an account: settings.json's `user`, the owner (the checkout
      # is theirs, and so are the live links into it and sudo), then each of
      # its `otherUsers` (friends, family). Everyone's home is built from
      # home/main-user; home/other-users/<name>.nix, if there is one, adds
      # that person's own. NixOS and home-manager modules get the list as
      # `people`, and each home its own entry as `user`.
      people = [
        (
          settings.user
          // {
            owner = true;
            admin = true;
            inherit (settings) git;
          }
        )
      ]
      ++ map (
        u:
        {
          description = u.name;
          admin = false;
          git = null;
        }
        // u
        // {
          owner = false;
        }
      ) (settings.otherUsers or [ ]);

      hmModule =
        { host, ... }:
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";

          home-manager.extraSpecialArgs = {
            inherit
              host
              inputs
              settings
              people
              ;
          };
          home-manager.users = lib.listToAttrs (
            map (user: {
              inherit (user) name;
              value = {
                imports = [
                  ./home/main-user
                ]
                ++ lib.optional (builtins.pathExists ./home/other-users/${user.name}.nix) ./home/other-users/${user.name}.nix;
                _module.args.user = user;
              };
            }) people
          );
        };

      # Each folder hosts/<name> is built as nixosConfigurations.<name> with
      # that hostname. Every host gets the base role; hosts pick the others.
      mkHost =
        name:
        lib.nixosSystem {
          inherit system;

          specialArgs = {
            inherit inputs settings people;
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

      # nix develop ~/.dotfiles/nix#pentest (devshells/pentest/README.md)
      devShells.${system}.pentest = import ./devshells/pentest {
        pkgs = nixpkgs.legacyPackages.${system};
      };

      # one per folder in hosts/
      nixosConfigurations = lib.genAttrs (lib.attrNames (
        lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./hosts)
      )) mkHost;
    };
}
