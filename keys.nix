{ lib, pkgs, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
  loadKeys = pkgs.writeShellApplication {
    name = "load-keys";
    runtimeInputs = lib.optional isLinux pkgs.openssh;
    text = builtins.readFile ./scripts/load-keys.sh;
  };
  refreshSigning = pkgs.writeShellApplication {
    name = "refresh-git-signing";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.gawk
      pkgs.git
      pkgs.gnupg
    ];
    text = builtins.readFile ./scripts/refresh-git-signing.sh;
  };
in
{
  home.packages = [
    loadKeys
    refreshSigning
  ];
  services.ssh-agent.enable = isLinux;

  programs.gpg = {
    enable = true;
    # Manage GnuPG and the private directory, but leave existing gpg.conf alone.
    settings = lib.mkForce { };
  };
  # Darwin's GnuPG includes pinentry-mac and starts its own agent on demand.
  services.gpg-agent = lib.mkIf isLinux {
    enable = true;
    enableZshIntegration = false; # zsh.nix already exports GPG_TTY.
    pinentry.package = pkgs.pinentry-curses;
  };

  programs.git = {
    settings.gpg.openpgp.program = lib.getExe pkgs.gnupg;
    includes = [ { path = "home-signing.inc"; } ];
  };

  # Discover keys on the host, never during flake evaluation.
  home.activation.refreshGitSigning = lib.hm.dag.entryAfter [ "linkGeneration" "reloadSystemd" ] ''
    run ${lib.getExe refreshSigning}
  '';
}
