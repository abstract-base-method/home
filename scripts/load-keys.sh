# Use Apple's ssh-add even if another OpenSSH is earlier on PATH.
add=(ssh-add)
if [[ $OSTYPE == darwin* ]]; then
    add=(/usr/bin/ssh-add --apple-use-keychain)
fi

shopt -s nullglob dotglob globstar
keys=()
for file in "$HOME"/.ssh/**/*; do
    [[ -f $file && -r $file ]] || continue
    # Check only the header. Encrypted keys may need an interactive prompt.
    IFS= read -r -n 80 header < "$file" || continue
    case $header in
        "-----BEGIN OPENSSH PRIVATE KEY-----" | "-----BEGIN RSA PRIVATE KEY-----" | \
        "-----BEGIN EC PRIVATE KEY-----" | "-----BEGIN DSA PRIVATE KEY-----" | \
        "-----BEGIN PRIVATE KEY-----" | "-----BEGIN ENCRYPTED PRIVATE KEY-----")
            keys+=("$file") ;;
    esac
done

if (( ${#keys[@]} == 0 )); then
    echo "No SSH private keys found in ~/.ssh."
    exit 0
fi

"${add[@]}" "${keys[@]}"
