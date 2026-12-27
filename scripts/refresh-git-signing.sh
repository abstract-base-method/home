dir=${XDG_CONFIG_HOME:-$HOME/.config}/git
include=$dir/home-signing.inc

# Ignore our own include when checking for a user-selected key.
format=$(git config --global --no-includes --get gpg.format || true)
if [[ -n $format && $format != openpgp ]]; then
    rm -f "$include"
    exit 0
fi
preferred=$(git config --global --no-includes --get user.signingKey || true)

# A primary key can be offline while its signing subkey is available.
# Uppercase S describes the whole key, lowercase s the individual component.
keys=$(gpg --batch --with-colons --with-subkey-fingerprint --list-secret-keys |
    awk -F: -v preferred="$preferred" '
        BEGIN {
            preferred = toupper(preferred)
            sub(/^0X/, "", preferred)
            sub(/!$/, "", preferred)
        }
        function emit() {
            if (usable && matches) print primary
        }
        $1 == "sec" {
            emit()
            primary = ""
            matches = preferred == ""
            usable = 0
            signing = $12 ~ /S/ && $12 !~ /D/ && $2 !~ /^[redi]$/
        }
        $1 == "fpr" {
            if (!primary) primary = $10
            if (preferred ~ /^[0-9A-F]+$/ && $10 ~ (preferred "$")) matches = 1
        }
        ($1 == "sec" || $1 == "ssb") && signing && $12 ~ /s/ && $2 !~ /^[redi]$/ && $15 != "#" {
            usable = 1
        }
        END { emit() }
    ')

case $keys in
    "")
        rm -f "$include"
        echo "No matching GPG signing key. Leaving Git signing defaults unchanged."
        exit 0 ;;
    *$'\n'*)
        rm -f "$include"
        echo "Multiple GPG signing keys. Set user.signingKey in ~/.gitconfig and run refresh-git-signing." >&2
        exit 0 ;;
esac

mkdir -p "$dir"
tmp=$(mktemp "$include.XXXXXX")
trap 'rm -f "$tmp"' EXIT
cat > "$tmp" <<EOF
[user]
    signingKey = $keys
[gpg]
    format = openpgp
[commit]
    gpgSign = true
[tag]
    gpgSign = true
[push]
    gpgSign = if-asked
EOF
mv "$tmp" "$include"
