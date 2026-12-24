{ pkgs, ... }:
{
  programs.neovim = {
    enable = true;
    # Build the pinned Neovim release from source while allowing cached dependencies.
    package = pkgs.neovim-unwrapped.overrideAttrs {
      allowSubstitutes = false;
    };
  };
}
