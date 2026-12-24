{ lib, pkgs, ... }:
{
  config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    programs.aerospace.enable = true;

    # Keep AeroSpace's own start-at-login setting and preserve the TOML comments.
    home.file.".aerospace.toml".source = ./aerospace.toml;
  };
}
