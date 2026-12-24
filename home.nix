{ pkgs, ... }:
{
  imports = [
    ./aerospace.nix
    ./fzf.nix
    ./neovim.nix
    ./ripgrep.nix
    ./zsh.nix
  ];

  home = {
    username = builtins.getEnv "USER";
    homeDirectory = builtins.getEnv "HOME";
    stateVersion = "26.11";
  };

  targets.genericLinux.enable =
    pkgs.stdenv.hostPlatform.isLinux
    && !(builtins.pathExists "/etc/NIXOS")
    && !(builtins.pathExists "/run/current-system/nixos-version");
}
