{ lib, pkgs, ... }:
let
  family = "Paper Mono";
in
{
  home.packages = [ pkgs.paper-mono ];

  fonts.fontconfig = {
    enable = true;
    defaultFonts.monospace = [ family ];
  };

  # Clear any family lists from Ghostty's legacy config before setting the
  # regular family. Ghostty derives bold and italic styles from it.
  xdg.configFile."ghostty/config.ghostty".text = ''
    font-family =
    font-family-bold =
    font-family-italic =
    font-family-bold-italic =
    font-family = ${family}
    window-title-font-family = ${family}
  '';

  # Apply the GUI font before the selected Neovim profile loads its init.lua.
  programs.neovim = {
    sideloadInitLua = true;
    initLua = ''vim.opt.guifont = "${family}"'';
  };

  # Change only the terminal typeface, preserving the rest of Rex's preferences.
  home.activation.rexFont = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run /usr/bin/defaults write com.superlogical.rex Workspace.terminalFontName -string ${lib.escapeShellArg family}
    ''
  );
}
