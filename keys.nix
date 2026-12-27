{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
  gnupg = config.programs.gpg.package;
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
      gnupg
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
    # Upstream declared 2.5 stable in 2.5.16. Nixpkgs still uses the old name.
    package =
      if lib.versionOlder pkgs.gnupg.version "2.5.16" then pkgs.gnupg_25_experimental else pkgs.gnupg;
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
    settings.gpg.openpgp.program = lib.getExe gnupg;
    includes = [ { path = "home-signing.inc"; } ];
  };

  # Discover keys on the host, never during flake evaluation.
  home.activation.refreshGitSigning = lib.hm.dag.entryAfter [ "linkGeneration" "reloadSystemd" ] ''
    run ${lib.getExe refreshSigning}
  '';
}
