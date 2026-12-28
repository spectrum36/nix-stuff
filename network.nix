{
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

  services.tailscale.enable = true;
}
