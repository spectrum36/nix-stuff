{ pkgs, ... }: let
  fzfm = pkgs.writeShellApplication {
    name = "fzfm";
    runtimeInputs = with pkgs; [
      fzf
      lsd
      bat
      chafa
      ffmpeg
      trash-cli
      xdg-utils
    ];

    text = builtins.readFile ( pkgs.fetchurl {
      url = "https://https://codeberg.org/JakeAtLinux/fzfm";
      sha256 = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
    });
  };
in {
  environment.systemPackages = [ fzfm ];
}
  
