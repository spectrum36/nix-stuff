{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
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
    feishin
    easyeffects
    python314
    prismlauncher
    python314Packages.huggingface-hub
    docker
    docker-compose
    libX11
    bluetuith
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
    fzf
    lsd
  ];
}
