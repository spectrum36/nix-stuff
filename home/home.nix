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

      interactiveShellInit = ''
        functions --copy fish_prompt _original

        function fish_prompt
          if test $SHLVL -gt 0
            set_color cyan
            echo -n "[nix] "
            set_color normal
          end

          _original
        end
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
