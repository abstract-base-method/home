#!/bin/sh
set -eu

# Only the shell probes the host. Pass the same explicit inputs to both
# Home Manager operations without changing the checkout or flake.lock.
host=$(mktemp)
trap 'rm -f "$host"' EXIT
system=$(nix config show system)
username=$(id -un)
isNixOS=false
if [ -e /etc/NIXOS ] || [ -e /run/current-system/nixos-version ]; then
    isNixOS=true
fi

nix run .#jq -- -n \
    --arg system "$system" \
    --arg username "$username" \
    --arg homeDirectory "$HOME" \
    --argjson isNixOS "$isNixOS" \
    '$ARGS.named' > "$host"

"$@" --override-input host "path:$host"
