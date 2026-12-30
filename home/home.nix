{ config, pkgs, ... }: {
  imports = [
  ];
  programs.home-manager.enable = true;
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
