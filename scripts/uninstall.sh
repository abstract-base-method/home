#!/bin/sh
set -eu

die() {
    echo "$*" >&2
    exit 1
}

[ "$(id -u)" != 0 ] || die "Run make uninstall as your regular user, without sudo."
[ -z "${DRY_RUN+x}" ] || die "Unset DRY_RUN to uninstall, or use make -n uninstall."
case "$HOME" in
    /?*) ;;
    *) die "Expected an absolute home directory other than /." ;;
esac

state=${XDG_STATE_HOME:-$HOME/.local/state}
config=${XDG_CONFIG_HOME:-$HOME/.config}
mode=${NIX_INSTALL:-auto}
case "$mode" in
    auto|never) ;;
    *) die "Set NIX_INSTALL to auto or never." ;;
esac
if [ -e /etc/NIXOS ] || [ -e /run/current-system/nixos-version ]; then
    mode=never
fi

# Confirm once, before changing the Home Manager profile or asking for sudo.
echo "This removes $USER's standalone Home Manager configuration and all its generations."
if [ "$mode" = never ]; then
    echo "The setup tools will be removed from your profile. System Nix will be kept."
else
    echo "This also permanently deletes Nix, /nix and ALL users' Nix packages,"
    echo "including any existing installation, and your Nix settings and profiles."
    echo "On a managed host, cancel and use make uninstall NIX_INSTALL=never."
fi
printf 'Type uninstall to continue: '
IFS= read -r answer && [ "$answer" = uninstall ] || die "Cancelled."

# Use the host's utilities even after the Nix profile and store disappear.
nix_path=$PATH
if [ "$mode" = auto ]; then
    export PATH=/usr/bin:/bin:/usr/sbin:/sbin
    os=$(uname -s)
    if [ -d "$config/nix" ]; then
        case "$(pwd -P)/" in
            "$(cd "$config/nix" && pwd -P)/"*) die "Move this checkout outside $config/nix first." ;;
        esac
    fi
    [ ! -L /nix ] && [ -d /nix/store ] && [ -d /nix/var/nix ] ||
        die "No standard Nix store found at /nix."
    [ ! -e /nix/nix-installer ] && [ ! -e /run/current-system ] ||
        die "Use make uninstall NIX_INSTALL=never and the system's own Nix uninstaller."
    case "$os" in
        Darwin)
            info=$(diskutil info -plist /nix)
            volume_field() {
                printf '%s\n' "$info" | plutil -extract "$1" raw -o - -
            }
            uuid=$(volume_field VolumeUUID)
            [ "$(volume_field MountPoint)" = /nix ] &&
                [ "$(volume_field FilesystemType)" = apfs ] &&
                [ "$(volume_field VolumeName)" = "Nix Store" ] &&
                [ -n "$uuid" ] || die "Refusing to delete an unrecognized /nix volume."
            sudo -v
            ;;
        Linux)
            awk '$5 ~ /^\/nix(\/|$)/ {exit 1}' /proc/self/mountinfo ||
                die "Cannot safely remove /nix. Check for mounts at or under /nix."
            if [ -e /etc/systemd/system/nix-daemon.service ]; then
                sudo -v
            elif [ "$(stat -c %u /nix)" = "$(id -u)" ]; then
                mode=single
            else
                die "Unrecognized Linux installation. Use NIX_INSTALL=never to keep Nix."
            fi
            ;;
        *) die "Unsupported operating system: $os" ;;
    esac
fi

(
    export PATH="$nix_path"
    # Use the pinned Home Manager uninstall module, even without a nixpkgs channel.
    if [ -L "$state/nix/profiles/home-manager" ] ||
        [ -L "/nix/var/nix/profiles/per-user/$USER/home-manager" ] ||
        [ -L "$state/home-manager/gcroots/current-home" ]; then
        generation=$(sh scripts/with-host.sh nix build --no-link --print-out-paths .#homeConfigurations.uninstall.activationPackage)
        "$generation/activate"
    fi
    if [ "$mode" = never ]; then
        if [ -e "$HOME/.nix-profile/manifest.nix" ] || [ -e "$state/nix/profile/manifest.nix" ]; then
            nix-env --uninstall home-manager nixfmt-tree statix
        elif [ -e "$HOME/.nix-profile/manifest.json" ] || [ -e "$state/nix/profile/manifest.json" ]; then
            nix profile remove home-manager nixfmt-tree statix
        fi
    fi
)
[ "$mode" != never ] || exit 0

# Remove only installer edits. Keep any unrelated changes since installation.
if [ "$mode" = single ]; then
    for file in "$HOME/.bash_profile" "$HOME/.bash_login" "$HOME/.profile" \
        "$HOME/.bashrc" "$HOME/.zshenv" "$HOME/.zshrc"; do
        if [ -f "$file" ] && [ ! -L "$file" ] && grep -q '# added by Nix installer$' "$file"; then
            sed -i '/profile\.d\/nix\.sh.*# added by Nix installer$/d' "$file"
        fi
    done
else
    # BSD sed takes a separate argument for the backup suffix.
    set -- -i
    if [ "$os" = Darwin ]; then set -- -i ''; fi
    for file in /etc/bashrc /etc/bash.bashrc /etc/profile /etc/zshrc /etc/zsh/zshrc \
        /etc/profile.d/nix.sh /etc/fish/conf.d/nix.fish /usr/local/etc/fish/conf.d/nix.fish \
        /opt/homebrew/etc/fish/conf.d/nix.fish /opt/local/etc/fish/conf.d/nix.fish; do
        [ -f "$file" ] || continue
        [ ! -L "$file" ] || continue
        grep -q '/nix-daemon\.' "$file" || continue
        # Both sh and fish use a five-line block bracketed by these markers.
        sudo sed "$@" '/^# Nix$/ {
            N
            N
            N
            N
            /nix-daemon\..*# End Nix$/d
        }' "$file"
        backup=$file.backup-before-nix
        if [ -f "$backup" ] && diff -Bq "$backup" "$file" >/dev/null; then
            sudo mv "$backup" "$file"
        elif [ ! -e "$backup" ] && ! grep -q '[^[:space:]]' "$file"; then
            sudo rm -f "$file"
        fi
    done
fi

if [ "$os" = Darwin ]; then
    for service in org.nixos.nix-daemon org.nixos.darwin-store; do
        plist=/Library/LaunchDaemons/$service.plist
        if sudo launchctl print "system/$service" >/dev/null 2>&1; then
            sudo launchctl bootout "system/$service"
        fi
        sudo rm -f "$plist"
    done
    if group=$(dscl . -read /Groups/nixbld PrimaryGroupID 2>/dev/null); then
        members=$(dscl . -search /Users PrimaryGroupID "${group##* }")
        for user in $(printf '%s\n' "$members" | awk '$1 ~ /^_nixbld[0-9]+$/ {print $1}'); do
            sudo dscl . -delete "/Users/$user"
        done
        sudo dscl . -delete /Groups/nixbld
    fi
    if [ -f /etc/fstab ]; then
        sudo sed -i '' -E '/^(UUID|LABEL)=[^[:space:]]+[[:space:]]+\/nix[[:space:]]+apfs[[:space:]]/d' /etc/fstab
    fi
    if [ -f /etc/synthetic.conf ]; then
        sudo sed -i '' '/^nix$/d' /etc/synthetic.conf
    fi
    sudo diskutil apfs deleteVolume "$uuid"
    keychain=/Library/Keychains/System.keychain
    if sudo security find-generic-password -s "$uuid" "$keychain" >/dev/null 2>&1; then
        sudo security delete-generic-password -s "$uuid" "$keychain"
    fi
    root=/var/root
    echo "The empty /nix mount point will disappear after reboot."
elif [ "$mode" = single ]; then
    find /nix -type d -exec chmod u+w {} +
    find /nix -mindepth 1 -delete
    rmdir /nix 2>/dev/null || sudo rmdir /nix
else
    sudo systemctl stop nix-daemon.socket nix-daemon.service
    sudo systemctl disable nix-daemon.socket nix-daemon.service
    sudo rm -f /etc/systemd/system/nix-daemon.service /etc/systemd/system/nix-daemon.socket \
        /etc/tmpfiles.d/nix-daemon.conf
    sudo systemctl daemon-reload
    group=$(awk -F: '$1 == "nixbld" {print $3}' /etc/group)
    if [ -n "$group" ]; then
        awk -F: -v gid="$group" '$4 == gid && $1 ~ /^nixbld[0-9]+$/ {print $1}' /etc/passwd |
        while IFS= read -r user; do
            sudo userdel "$user"
        done
        sudo groupdel nixbld
    fi
    sudo rm -rf --one-file-system /nix
    root=/root
fi

if [ "$mode" != single ]; then
    sudo rm -rf /etc/nix "$root/.nix-profile" "$root/.nix-defexpr" "$root/.nix-channels" \
        "$root/.cache/nix" "$root/.local/state/nix" "$root/.local/share/nix"
fi
rm -rf "$HOME/.nix-profile" "$HOME/.nix-defexpr" "$HOME/.nix-channels" \
    "$state/nix" "${XDG_DATA_HOME:-$HOME/.local/share}/nix" \
    "${XDG_CACHE_HOME:-$HOME/.cache}/nix" "$config/nix"
echo "Nix removed. Start a new login shell."
