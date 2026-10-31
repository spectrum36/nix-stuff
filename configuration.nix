# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .

{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  # SOPS for encrypted secrets (Discord bot credentials)
  sops = {
    age.keyFile = "/home/spec/.config/sops/age/keys.txt";
    secrets."hermes-agent" = {
      sopsFile = ./secrets/hermes.env.sops;
      owner = "spec";
      group = "users";
      # sops-nix decrypts this to /run/secrets/hermes-discord
      # The decrypted file is in .env format (KEY=VALUE pairs)
    };
  };

  home-manager.extraSpecialArgs = {
    hermesSopsPath = config.sops.secrets."hermes-agent".path;
  };

  system.stateVersion = "25.05";
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Use the systemd-boot EFI boot loader.
  boot = {
    loader = {
      limine.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernel.sysctl."vm-swappiness" = 10;
    kernelPackages = pkgs.linuxPackages_7_2;
    supportedFilesystems = [ "nfs" ];
  };

  powerManagement.cpuFreqGovernor = "performance";

  #temp settings to build cuda
  swapDevices = [
    {
      device = "/swap";
      size = 16 * 1024;
    }
  ];
  nix.settings = {
    cores = 16;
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
  };
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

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

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services = {
    xserver.enable = true;
    displayManager.ly = {
      enable = true;
    };
    desktopManager.plasma6.enable = true;
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # Use the WirePlumber session manager
    #wireplumber.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with 'passwd'.
  users.users."spec" = {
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

  #shell config
  users.extraUsers.spec = {
    shell = pkgs.fish;
  };

  # Allow unfree packages
  nixpkgs = {
    config = {
      allowUnfree = true;
      cudaSupport = true;
      cudaCapabilities = [ "12.0" ];
    };
  };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true;
        fastConnectable = true;
      };
      Policy = {
        AutoEnable = true;
      };
    };
  };
  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  services.logind.settings.Login.HandleLidSwitch = "ignore";

  # nvidia config
  services.xserver.videoDrivers = [
    "nvidia"
  ];
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = false; # enable if you get graphical issues
      powerManagement.finegrained = false;
      open = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.latest;
      dynamicBoost.enable = true;
      prime = {
        sync.enable = true;
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };
  };


  services.thermald.enable = true;

  #nerdfonts
  fonts.packages = builtins.filter lib.attrsets.isDerivation (builtins.attrValues pkgs.nerd-fonts);

  services.tailscale.enable = true;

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
    enable = false;
    description = "easyeffects";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.easyeffects}/bin/easyeffects -w";
      Restart = "on-failure";
    };
  };

  #nfs stuff
  fileSystems = {
    "/home/spec/servers/zero-node" = {
      device = "zero-node:/home/spec";
      fsType = "nfs";
    };
    "/home/spec/servers/nix-node" = {
      device = "nix-node:/home/spec";
      fsType = "nfs";
    };
    "/home/spec/servers/torment-node" = {
      device = "torment-node:/home/spec";
      fsType = "nfs";
    };
  };

  #enable docker service
  virtualisation.docker.enable = true;
}
