{
  config,
  lib,
  pkgs,
  ...
}:
let
  profile = "nvim-home";
  configDir = "${config.xdg.configHome}/${profile}";
in
{
  programs.neovim = {
    enable = true;
    # Build the pinned Neovim release from source while allowing cached dependencies.
    package = pkgs.neovim-unwrapped.overrideAttrs {
      allowSubstitutes = false;
    };

    # Keep the original ~/.config/nvim and its plugin checkouts independent.
    extraWrapperArgs = [
      "--set-default"
      "NVIM_APPNAME"
      profile
    ];
    extraPackages = with pkgs; [
      curl
      fd
      git
      gnumake
      go
      nodejs
      opencode
      stdenv.cc
      tree-sitter
      unzip
    ];
  };

  xdg.configFile = {
    "${profile}/init.lua".source = ./nvim/init.lua;
    "${profile}/lua".source = ./nvim/lua;
    "${profile}/pins/lazy-lock.json".source = ./nvim/lazy-lock.json;
    "${profile}/pins/lazyvim.json".source = ./nvim/lazyvim.json;
  };

  # Before the links switch, pins/ still contains the previous generation.
  # Advance clean copies only. Lazy and :LazyExtras need regular writable files.
  home.activation.neovimPins = lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] ''
    nvimDir=${lib.escapeShellArg configDir}
    run mkdir -p "$nvimDir"
    for name in lazy-lock.json lazyvim.json; do
      live="$nvimDir/$name"
      seed="${./nvim}/$name"
      if [[ -L "$live" ]]; then
        echo "Leaving Neovim symlink untouched: $live" >&2
      elif cmp -s "$live" "$seed"; then
        continue
      elif [[ ! -e "$live" ]] || cmp -s "$live" "$nvimDir/pins/$name"; then
        run install -m 644 -T "$seed" "$live"
      else
        echo "Keeping local changes in $live. Run make nvim-lock to import them." >&2
      fi
    done
  '';
}
