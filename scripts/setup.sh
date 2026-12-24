#!/bin/sh
set -eu

if ! command -v nix >/dev/null 2>&1; then
    if [ -e /etc/NIXOS ] || [ -e /run/current-system/nixos-version ]; then
        echo "NixOS detected. Enable Nix in your system configuration." >&2
        exit 1
    fi
    case "${NIX_INSTALL:-auto}" in
        auto) ;;
        never)
            echo "Nix is missing. Ask your administrator to provide Nix on PATH." >&2
            exit 1
            ;;
        *) echo "Set NIX_INSTALL to auto or never." >&2; exit 1 ;;
    esac

    case "$(uname -s)" in
        Darwin) mode=--daemon ;;
        Linux)
            if [ -d /run/systemd/system ] && [ ! -e /sys/fs/selinux/enforce ]; then
                mode=--daemon
            else
                mode=--no-daemon
            fi
            ;;
        *) echo "Unsupported operating system: $(uname -s)" >&2; exit 1 ;;
    esac

    installer=$(mktemp)
    trap 'rm -f "$installer"' EXIT
    curl --proto '=https' --tlsv1.2 -fsSL https://nixos.org/nix/install -o "$installer"
    sh "$installer" "$mode"
fi

# Keep existing nix-env profiles in their original format.
set -- .#home-manager .#nixfmt-tree .#statix
if [ -e "$HOME/.nix-profile/manifest.nix" ] || [ -e "${XDG_STATE_HOME:-$HOME/.local/state}/nix/profile/manifest.nix" ]; then
    paths=$(nix build --no-link --print-out-paths "$@")
    printf '%s\n' "$paths" | xargs nix-env --install
elif nix profile add --help >/dev/null 2>&1; then
    nix profile add "$@"
else
    # Older Nix releases only provide the install subcommand.
    nix profile install "$@"
fi
