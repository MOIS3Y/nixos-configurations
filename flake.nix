# █▀▄▀█ ▄▀█ █ █▄░█   █▀▀ █░░ ▄▀█ █▄▀ █▀▀ ▀
# █░▀░█ █▀█ █ █░▀█   █▀░ █▄▄ █▀█ █░█ ██▄ ▄
# -- -- -- -- -- -- -- -- -- -- -- -- -- -
# https://github.com/MOIS3Y/nixos-configurations

{
  description = "NixOS configurations for my devices";

  nixConfig = {
    extra-substituters = [ "https://mois3y.cachix.org" ];
    extra-trusted-public-keys = [
      "mois3y.cachix.org-1:DdCvRmrGrXyR+lG9dPP9n+IQh7v6aa/mL2kJ22gFKII="
    ];
  };

  inputs = {
    # Core:
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Appearance:
    # TODO: Drop this input and overlay once nixpkgs ships Dux Icons.
    # https://github.com/NixOS/nixpkgs/pull/604590
    dux-icons = {
      url = "github:duxlabs-dev/dux-icons/v2.2.1";
      flake = false;
    };
    distro-grub-themes = {
      url = "github:AdisonCavani/distro-grub-themes";
    };
    matugen-nix = {
      url = "github:MOIS3Y/matugen-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    assets4nix = {
      url = "github:MOIS3Y/assets4nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Programs:
    aladdin-nix = {
      url = "github:MOIS3Y/aladdin-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dion-nix = {
      url = "github:MOIS3Y/dion-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    yandex-music-nix = {
      url = "github:MOIS3Y/yandex-music-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dux-plugin-registry = {
      url = "github:duxlabs-dev/dux-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix4nvchad = {
      url = "github:nix-community/nix4nvchad";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nvchad-starter.follows = "nvchad-on-steroids";
    };
    nvchad-on-steroids = {
      url = "github:MOIS3Y/nvchad-on-steroids";
      flake = false;
    };
    mdgreet = {
      url = "github:MOIS3Y/mdgreet";
    };

    # Services:
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dsb = {
      url = "github:MOIS3Y/dsb";
      inputs.nixpkgs.follows = "nixpkgs";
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
    in
    {
      # ! -- -- -- -- -- Linux -- -- -- -- -- ! #
      nixosConfigurations = {
        # desktops:
        # -- -- -- -- -- -- -- --
        laptop = lib.nixosSystem {
          specialArgs = {
            inherit system inputs;
          };
          modules = [
            ./hosts/desktop-laptop/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                extraSpecialArgs = {
                  inherit system inputs;
                };
                backupFileExtension = "backup";
                useGlobalPkgs = true;
                useUserPackages = true;
                users = {
                  stepan = ./homes/stepan/home.nix;
                };
              };
            }
          ];
        };
        workstation = lib.nixosSystem {
          specialArgs = {
            inherit system inputs;
          };
          modules = [
            ./hosts/desktop-workstation/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                extraSpecialArgs = {
                  inherit system inputs;
                };
                backupFileExtension = "backup";
                useGlobalPkgs = true;
                useUserPackages = true;
                users = {
                  stepan = ./homes/stepan/home.nix;
                };
              };
            }
          ];
        };
        # servers:
        # -- -- -- -- -- -- -- --
        allsave = lib.nixosSystem {
          specialArgs = {
            inherit system inputs;
          };
          modules = [
            ./hosts/server-allsave/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                extraSpecialArgs = {
                  inherit system inputs;
                };
                backupFileExtension = "backup";
                useGlobalPkgs = true;
                useUserPackages = true;
                users = {
                  admserv = ./homes/admserv/home.nix;
                };
              };
            }
          ];
        };
        # vps:
        # -- -- -- -- -- -- -- --
        lyra = lib.nixosSystem {
          specialArgs = {
            inherit system inputs;
          };
          modules = [
            ./hosts/vps-lyra/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                extraSpecialArgs = {
                  inherit system inputs;
                };
                backupFileExtension = "backup";
                useGlobalPkgs = true;
                useUserPackages = true;
                users = {
                  admvps = ./homes/admvps/home.nix;
                };
              };
            }
          ];
        };
        polaris = lib.nixosSystem {
          specialArgs = {
            inherit system inputs;
          };
          modules = [
            ./hosts/vps-polaris/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                extraSpecialArgs = {
                  inherit system inputs;
                };
                backupFileExtension = "backup";
                useGlobalPkgs = true;
                useUserPackages = true;
                users = {
                  admvps = ./homes/admvps/home.nix;
                };
              };
            }
          ];
        };
        proxima = lib.nixosSystem {
          specialArgs = {
            inherit system inputs;
          };
          modules = [
            ./hosts/vps-proxima/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                extraSpecialArgs = {
                  inherit system inputs;
                };
                backupFileExtension = "backup";
                useGlobalPkgs = true;
                useUserPackages = true;
                users = {
                  admvps = ./homes/admvps/home.nix;
                };
              };
            }
          ];
        };
      };
      # ! -- -- -- -- -- DevShells -- -- -- -- !
      devShells.${system} = {
        default = nixpkgs.legacyPackages.${system}.mkShell {
          buildInputs = with nixpkgs.legacyPackages.${system}; [
            mdbook
            git-cliff
          ];
        };
      };
      # ! -- -- -- -- -- Checks -- -- -- -- -- !
      checks.${system} =
        let
          pkgs = nixpkgs.legacyPackages.${system};
          checkHost =
            name: host:
            pkgs.runCommand "check-${name}" {
              _trigger = builtins.typeOf host.config.system.build.toplevel;
            } "touch $out";
        in
        lib.mapAttrs checkHost self.nixosConfigurations;
    };
}
