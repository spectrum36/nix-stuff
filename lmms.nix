{ pkgs, lib, ... }: {
  nixpkgs.overlays = [
    (final: prev:
      let
        nixpkgs-wine94 = import
          (prev.fetchFromGitHub {
            owner = "NixOS";
            repo = "nixpkgs";
            rev = "f60836eb3a850de917985029feaea7338f6fcb8a"; #wineWow64Packages.stable: 9.3 -> 9.4
            sha256 = "Ln3mD5t96hz5MoDwa8NxHFq76B+V2BOppYf1tnwFBIc=";
          })
          {
            system = "x86_64-linux";
          };
      in
      {
        inherit (nixpkgs-wine94) yabridge yabridgectl;
      })
  ];

  environment = { 
    systemPackages = with pkgs; [ 
      lmms-full
      yabridge
      yabridgectl
    ]; 
  };
    
  musnix.enable = true;
  users.users."spec".extraGroups = [ "audio" ];
}
