# Prefer a tagged release until the channel packages it or a newer one.
_: prev:
let
  inherit (prev) lib;
  release =
    package: attrs:
    let
      version =
        if lib.hasSuffix "-Beta" attrs.version then
          lib.removeSuffix "-Beta" package.version
        else
          package.version;
    in
    if
      builtins.match "[0-9]+([.][0-9]+)*" version != null
      && lib.versionAtLeast package.version attrs.version
    then
      package
    else
      package.overrideAttrs attrs;

  githubRelease =
    package:
    {
      version,
      hash,
      tag ? "v${version}",
      ...
    }@attrs:
    release package (
      removeAttrs attrs [
        "hash"
        "tag"
      ]
      // {
        src = package.src.override {
          inherit hash tag;
          rev = null;
        };
      }
    );
in
{
  fzf = githubRelease prev.fzf {
    version = "0.77.0";
    hash = "sha256-lEOZcUXsUr4a4io7Eu0ejJXYT/sDcnCMhSMrx1UoMP0=";
  };
  lazygit = githubRelease prev.lazygit {
    version = "0.69.0";
    hash = "sha256-/Q3rI0vrPCjG4s8tEGkwrOjGQ/816LqpPdVGRKhTEV8=";
  };
  tree-sitter = githubRelease prev.tree-sitter {
    version = "0.27.3";
    hash = "sha256-mHOBEzH6B20WCU5ITHxCZdM7vAPJJGhjBO/jxSmXx94=";
    cargoHash = "sha256-BAfdGkCv0CqgUNF0HYPncInJ0ZbOC3cg/MJE8Lwrh2A=";
  };

  # Nixpkgs tracks commits for these tools. Use their last tagged releases.
  nix-zsh-completions = githubRelease prev.nix-zsh-completions rec {
    version = "0.5.1";
    tag = version;
    hash = "sha256-bgbMc4HqigqgdkvUe/CWbUclwxpl17ESLzCIP8Sz+F8=";
  };
  statix = githubRelease prev.statix {
    version = "0.5.8";
    hash = "sha256-bMs3XMiGP6sXCqdjna4xoV6CANOIWuISSzCaL5LYY4c=";
    cargoHash = "sha256-Pi1q2qNLjQYr3Wla7rqrktNm0StszB2klcfzwAnF3tE=";
    buildFeatures = [ "json" ];
  };

  pinentry-curses = release prev.pinentry-curses rec {
    version = "1.3.3";
    src = prev.fetchurl {
      url = "mirror://gnupg/pinentry/pinentry-${version}.tar.bz2";
      hash = "sha256-wpcPFtavtm7N38p2fXQ5NshiOb/5Nu7X/XWXpnhBS2M=";
    };
    # 1.3.3 detects ar itself. Use its shipped configure script.
    patches = [ ];
    nativeBuildInputs = lib.remove prev.autoreconfHook prev.pinentry-curses.nativeBuildInputs;
    env.NIX_LDFLAGS = lib.optionalString prev.stdenv.hostPlatform.isDarwin "-liconv";
  };

  vale = githubRelease prev.vale {
    version = "3.34.0";
    hash = "sha256-UFZbaTH9R7aF1q54POrCUn+1UrizVszVgE4hQy0ulPI=";
    vendorHash = "sha256-4ReECPlORvxcJIkC396ZCWl/AvOT4QZRQG+YZD3Ti1s=";
  };

  vfkit = githubRelease prev.vfkit rec {
    version = "0.6.4";
    hash = "sha256-ay1qzVJpflxszoF6GkQymM/NkEazbC8j5W5lJSvhzX0=";
    vendorHash = "sha256-c+ZiAgy8b0ucc8gHEUDZvgAWerP3fX9crI3XI75x8M4=";
    ldflags = map (lib.replaceString prev.vfkit.version version) prev.vfkit.ldflags;
  };

  # AeroSpace only publishes beta releases.
  aerospace = release prev.aerospace rec {
    version = "0.23.0-Beta";
    src = prev.fetchzip {
      url = "https://github.com/nikitabobko/AeroSpace/releases/download/v${version}/AeroSpace-v${version}.zip";
      hash = "sha256-4qrUipy0/Macwv6Pz3ByNPpT2m/kpl2kCj+QzeBvA44=";
    };
  };
}
