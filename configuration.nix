{ config, lib, pkgs, inputs, ... }: {
  system.stateVersion = "26.11";
 
  sops = {
    age.keyFile = "/home/spec/.config/sops/age/keys.txt";
    
    secrets.token = {
      sopsFile = ./secrets.yaml;
      owner = "spec";
      group = "users";
    };
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix = {
    settings = {
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    settings = {
      cores = 16;
    };
  };

  # Set your time zone.
  time.timeZone = "America/Chicago";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  networking = {
    hostName = "nix-nexus"; # Define your hostname.
    firewall = {
      enable = true;
      extraCommands = ''
        iptables -A nixos-fw -p udp -d 224.0.0.0/4 -j nixos-fw-accept
        iptables -A nixos-fw -p udp -s 224.0.0.0/4 -j nixos-fw-accept
      '';
      allowedTCPPorts = [
        80
        443
        8080
        8000
        5000
        5001
      ];
    };
    networkmanager.enable = true;
  };

  security = { 
    rtkit.enable = true;

    sudo.extraRules = [
      {
        users = [ "spec" ];
        commands = [
          {
            command = "ALL";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };
  
  services = {
    displayManager.ly = {
      enable = true;
    };
      
    desktopManager.plasma6.enable = true;

    #mouse config
    logiops = {
      enable = true;
      config = {
        devices = [
          {
            name = "MX Master 3S";
            dpi = 3500;
          }
        ];
      };
    };
    
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
    };
    
    pulseaudio.enable = false;

    printing.enable = true;

    tailscale.enable = true;

    xserver = {
      enable = true;
      xkb = {
        layout = "us";
        variant = "";
      };
    };

  };

  # Define a user account. Don't forget to set a password with 'passwd'.
  users = {
    users."spec" = {
      isNormalUser = true;
      description = "spec";
      extraGroups = [
        "networkmanager"
        "wheel"
        "docker"
      ];
    
      packages = with pkgs; [
        kdePackages.kate
        #  thunderbird
      ];
      linger = true;
    };
    extraUsers.spec = {
      shell = pkgs.fish;
    };
   };

  # Allow unfree packages
  nixpkgs = {
    config = {
      allowUnfree = true;
      cudaSupport = true;
      cudaCapabilities = [ "12.0" ];
    };
  };

  #xdg config for discord screenshare
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-hyprland
      pkgs.xdg-desktop-portal-gtk
    ];
    configPackages = [ pkgs.hyprland ];
  };
  environment.sessionVariables.NIXOS_OZONE_WL = "1";


  #easyeffects stuff
  programs.dconf.enable = true;
  systemd.user.services.easyeffects = {
    enable = true;
    description = "easyeffects";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.easyeffects}/bin/easyeffects -w";
      Restart = "on-failure";
    };
  };

  #enable docker service
  virtualisation.docker.enable = true;

  #font config
  fonts = {
    packages = builtins.filter lib.attrsets.isDerivation (builtins.attrValues pkgs.nerd-fonts);
    fontconfig = {
      enable = true;
      defaultFonts = {
        sansSerif = [ "Hack Nerd Font" ];
        serif = [ "Hack Nerd Font" ];
        monospace = [ "Hack Nerd Font Mono" ];
      };
    };
  };
}
