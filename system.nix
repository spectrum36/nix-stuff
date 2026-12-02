{ pkgs, config, ... }: {
  # Use the systemd-boot EFI boot loader.
  boot = {
    loader = {
      limine.enable = true;
      efi.canTouchEfiVariables = true;
    };

    kernelModules = [ "kvm-intel" ];

    kernel.sysctl."vm-swappiness" = 10;
    kernelPackages = pkgs.linuxPackages_latest;
    supportedFilesystems = [ "nfs" ];
  };

  powerManagement.cpuFreqGovernor = "performance";

  swapDevices = [
    {
      device = "/swap";
      size = 16 * 1024;
    }
  ];

  # nvidia config
  services = {
    xserver.videoDrivers = [
      "nvidia"
    ];

    thermald.enable = true;

    logind.settings.Login.HandleLidSwitch = "ignore";
  };

  hardware = {
    bluetooth = {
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
}
