{ config, pkgs, ... }: {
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

      plugins = [
        {name = "grc"; src = pkgs.fishPlugins.grc.src;}
        {name = "pure"; src = pkgs.fishPlugins.pure.src;}
        {name = "autopair"; src = pkgs.fishPlugins.autopair.src;}
        {name = "colored-man-pages"; src = pkgs.fishPlugins.colored-man-pages.src;}
      ];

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
