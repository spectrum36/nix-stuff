{ pkgs, config, ... }: {
  imports = [
    ./hardware-configuration.nix
  ];

  boot = {
    loader = {
      limine.enable = true;
      efi.canTouchEfiVariables = true;
    };

    kernelModules = [ "kvm-intel" ];

    kernel.sysctl."vm-swappiness" = 10;
    kernelPackages = pkgs.linuxPackages_6_18;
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
    bootvine.enable = true;
    xserver.videoDrivers = [
      "nvidia"
    ];

    thermald.enable = true;

    logind.settings.Login.HandleLidSwitch = "ignore";
  };

  hardware = {
    logitech.wireless.enable = true;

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
}
