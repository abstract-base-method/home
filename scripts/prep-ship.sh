root=$(git rev-parse --show-toplevel)
heading "Choose changes to commit"

# Offer new files to Git's patch picker without staging tracked deletions.
(
    tmp=$(mktemp -d)
    git ls-files --others --exclude-standard --full-name -z -- . | LC_ALL=C sort -z > "$tmp/new"

    # shellcheck disable=SC2329 # Invoked by the subshell's EXIT trap.
    cleanup() {
        # Only remove our own intent-to-add entries that are still unstaged.
        if [[ -s $tmp/new ]]; then
            git -C "$root" diff --no-renames --diff-filter=A --name-only -z |
                LC_ALL=C sort -z | LC_ALL=C comm -z -12 "$tmp/new" - |
                git -C "$root" update-index --force-remove -z --stdin
        fi
        rm -rf "$tmp"
    }
    trap cleanup EXIT
    if [[ -s $tmp/new ]]; then
        git -C "$root" --literal-pathspecs add -N --pathspec-from-file="$tmp/new" --pathspec-file-nul
    fi
    git add -p -- .
)

if git diff --cached --quiet; then
    fail "Nothing staged. No commit created."
fi

prompt() {
    local value
    while true; do
        value=$(gum input --header "$3" --prompt "$1 › " --placeholder "$2" --char-limit=0) || return 1
        if [[ $value == *[![:space:]]* ]]; then
            printf '%s' "$value"
            return
        fi
        gum style --faint "$1 is required." >&2
    done
}

category=$(gum choose --header "Category" --cursor "› " feat fix chore vibe doc)
scope=$(prompt Scope "Which part changed?" "$category")
summary=$(prompt Summary "What changed?" "$category($scope)")
message="$category($scope): $summary"

heading "Staged changes"
git diff --cached --stat
gum style --border rounded --padding "0 1" --bold "$message"
gum confirm --affirmative "Commit" --negative "Cancel" "Create this commit?" ||
    fail "Commit canceled. Selected changes are still staged."
git commit -m "$message"
