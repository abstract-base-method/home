{ pkgs, ... }:
{
  imports = [
    ./aerospace.nix
    ./btop.nix
    ./delta.nix
    ./fonts.nix
    ./fzf.nix
    ./git-commands.nix
    ./gum.nix
    ./jq.nix
    ./jujutsu.nix
    ./lazygit.nix
    ./neovim.nix
    ./ripgrep.nix
    ./starship.nix
    ./zsh.nix
  ];

  _module.args.eldritch = import ./eldritch.nix;

  home = {
    username = builtins.getEnv "USER";
    homeDirectory = builtins.getEnv "HOME";
    stateVersion = "26.11";

    packages = [
      pkgs.cloc
      pkgs.redis
      pkgs.zip
    ];
  };

  targets.genericLinux.enable =
    pkgs.stdenv.hostPlatform.isLinux
    && !(builtins.pathExists "/etc/NIXOS")
    && !(builtins.pathExists "/run/current-system/nixos-version");
}
