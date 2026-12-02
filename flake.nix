{
  description = "nixslop and flakeslop";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-master.url = "github:NixOS/nixpkgs/master";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    musnix.url = "github:musnix/musnix";
    noctalia.url = "github:noctalia-dev/noctalia";
    nixvim.url = "github:spectrum36/shark-nixvim";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:denful/import-tree";
    ftlman = {
      url ="github:afishhh/ftlman";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    home-manager,
    musnix,
    nixpkgs,
    nixpkgs-master,
    nixvim,
    noctalia,
    self,
    sops-nix,
    ftlman,  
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
          ./llm.nix
          ./mouse.nix
          ./sudoless.nix
          ./packages.nix
          ./network.nix
          ./system.nix
          ./lmms.nix
          musnix.nixosModules.musnix
          sops-nix.nixosModules.sops
          home-manager.nixosModules.home-manager {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = {
                inherit inputs;
              };
              users.spec = import ./home/home.nix;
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
