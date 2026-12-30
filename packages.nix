{ pkgs, ... }: 
  let
    sshKey = "/home/spec/.ssh/sharkey67";
  in
{
  environment.systemPackages = with pkgs; [
    wev
    htop
    freshfetch
    grimblast
    (pkgs.discord.override {
      unwrappedDiscord = pkgs.discord.unwrappedDiscord.overrideAttrs (old: {
        nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.jq ];
        postInstall = (old.postInstall or "") + ''
          for app in $out/opt/*/; do
            jq --arg root "''${app}modules" '. + { disableUpdater: true, localModulesRoot: $root }' \
              "$app/resources/build_info.json" > build_info.json
            install -m444 build_info.json "$app/resources/build_info.json"
          done
        '';
      });
    })
    zsh
    wget
    gh
    freshfetch
    fuzzel
    pcmanfm
    grim
    hyprpaper
    kitty
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    slurp
    lshw
    feishin
    easyeffects
    python314
    prismlauncher
    python314Packages.huggingface-hub
    docker
    docker-compose
    tmux
    vlc
    libX11
    bluetuith
    filezilla
    gimp
    libreoffice-qt
    hunspell
    hunspellDicts.en_US
    hyphenDicts.en_US
    git-filter-repo
    winboat
    freerdp
    ckan
    headsetcontrol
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

    ssh = {
      systemd-ssh-proxy.enable = false;
      extraConfig = ''
        Host woke-node
            Hostname woke-node
            User spec
            IdentityFile ${sshKey}

          Host zero-node
            Hostname zero-node
            User spec
            IdentityFile ${sshKey}

          Host shark-node
            Hostname shark-node
            User spec
            IdentityFile ${sshKey}

          Host nix-node
            Hostname nix-node
            User spec
            IdentityFile ${sshKey}

          Host torment-node
            Hostname torment-node
            User spec
            IdentityFile ${sshKey}
      '';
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
  };
}
