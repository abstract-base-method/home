{ lib, pkgs, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  # Exclude the optional krunkit helper. Its gfxstream dependency fails on macOS.
  podman = if isDarwin then pkgs.podman.override { krunkit.meta.platforms = [ ]; } else pkgs.podman;
in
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
    ./keys.nix
    ./lazygit.nix
    ./neovim.nix
    ./ripgrep.nix
    ./starship.nix
    ./zsh.nix
  ];

  _module.args.eldritch = import ./eldritch.nix;

  # Select vfkit instead of Podman's default libkrun provider.
  xdg.configFile = lib.mkIf isDarwin {
    "containers/containers.conf.d/10-podman-machine.conf".text = ''
      [machine]
      provider = "applehv"
    '';
  };

  # On macOS, nix-darwin manages Nix and schedules system-wide collection.
  nix = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    package = pkgs.nixVersions.latest;
    settings.extra-experimental-features = [
      "nix-command"
      "flakes"
    ];
    gc = {
      automatic = true;
      dates = "23:00";
    };
  };

  home = {
    stateVersion = "26.11";

    packages = [
      pkgs.cloc
      pkgs.codex
      pkgs.gh
      pkgs.opencode
      podman
      pkgs.redis
      pkgs.zip
    ];
  };
}
