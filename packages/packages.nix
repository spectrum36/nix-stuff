{ pkgs, ... }: 
{ 
  imports = [
    ./environment.nix
  ];

  services.openssh.enable = true;
  
  programs = {
    fish.enable = true;

    mosh = {
      enable = true;
    };

    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        zstd
      ];
    };

    hyprland = {
      enable = true;
      withUWSM = true;
      xwayland.enable = true;
    };

    firefox = {
      enable = true;
      package = pkgs.firefox-bin;
    };
 
    steam = {
      enable = true;
      protontricks.enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };

    #git config
    git = {
      enable = true;
      config = {
        user = {
          name = "spectrum36";
          email = "aidanrm36@gmail.com";
        };
        init.defaultBranch = "main";
      };
    };
    #obs stuff
    obs-studio = {
      enable = true;
      #package = pkgs.obs-studio;

      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-pipewire-audio-capture
        obs-vkcapture
        obs-gstreamer
      ];
    };

    yazi = {
      enable = true;
    };
  };
}
