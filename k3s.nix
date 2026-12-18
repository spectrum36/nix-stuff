{
  services.k3s = {
    enable = true;
    role = "agent";
    serverAddr = "torment-node:6443";
    tokenFile = config.sops.secrets.token.path;
    nodeTaint = [
      "dedicated=no-workloads:NoSchedule"
    ];
  };

  networking.firewall = {
    allowedUDPPorts = [
      8472
    ];
    allowedTCPPorts = [
      10250
      6443
      2379
      2380
    ];
  };

}
