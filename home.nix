{ lib, pkgs, ... }:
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

  # On macOS, nix-darwin manages Nix and schedules system-wide collection.
  nix = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    package = pkgs.nix;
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
      pkgs.redis
      pkgs.zip
    ];
  };
}
