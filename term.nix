{
  programs = {
    #fish config
    fish = {
      enable = true;
      interactiveShellInit = ''
        alias update="sudo nix flake update nixvim --flake /etc/nixos && sudo nixos-rebuild switch --flake /etc/nixos"
        alias upgrade="sudo nix flake update --flake /etc/nixos && sudo nixos-rebuild switch --flake /etc/nixos --upgrade"
        alias nix-test="sudo nixos-rebuild test"
        alias config="sudo nvim /etc/nixos/configuration.nix";
        alias nomad="/home/spec/Projects/python/nomadnet/.venv/bin/nomadnet"
      '';
    };

    starship = {
      enable = true;
      format = "$all$nix_shell$nodejs$lua$golang$rust$php$git_branch$git_commit$git_state$git_status\n$username$hostname$directory";
    };
  };
}
