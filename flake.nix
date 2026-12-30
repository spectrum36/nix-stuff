{
  description = "nixslop and flakeslop";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim.url = "github:spectrum36/shark-nixvim";

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ftlman = {
      url = "github:afishhh/ftlman";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    bootvine = {
      url = "git+https://codeberg.org/wvhulle/bootvine";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    bootvine,
    ftlman,
    home-manager,
    nixpkgs,
    nixvim,
    noctalia,
    self,
    sops-nix,
    ...
    }@inputs:
    let
      system = "x86_64-linux";
    in {
      nixosConfigurations.nix-nexus = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
          ./packages.nix
          ./system/system.nix
          ./system/hardware-configuration.nix
          bootvine.nixosModules.default
          sops-nix.nixosModules.sops
          home-manager.nixosModules.home-manager {
            home-manager = {
              backupFileExtension = "bak";
              overwriteBackup = true;
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = {
                inherit inputs;
              };
              users.spec = ./home/home.nix;
            };
          }
          { 
            environment.systemPackages = [
              nixvim.packages.${system}.default
              nixvim.packages.${system}.pvim
              noctalia.packages.${system}.default
              ftlman.packages.${system}.default
            ];
          }
        ];
    };
  };
}
