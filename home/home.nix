{ config, pkgs, ... }: {
  imports = [
    ./ssh.nix
  ];
  programs = {
    home-manager.enable = true;
  
    fish = {
      enable = true;

      shellAliases = {
        rebuild = "sudo nixos-rebuild switch";
        upgrade = "sudo nix flake update --flake /etc/nixos && sudo nixos-rebuild switch";
      };
      
      functions = {
        update = ''
          sudo nix flake update $argv --flake /etc/nixos
        '';
      };

      interactiveShellInit = ''
      '';
    };
  };

  home = {
    stateVersion = "26.11";
    file = { 
      ".config/fuzzel" = {
        source = ./fuzzel;
      };
      ".config/hypr" = {
        source = ./hypr;
      };
      ".config/kitty" = {
        source = ./kitty;
      };
    };
  };
}
