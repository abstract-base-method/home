branch=$(git branch --show-current)
[[ -n $branch ]] || fail "Switch to a branch before shipping."
prep-ship

remotes=$(git remote)
if [[ -z $remotes ]]; then
    gum style --faint "No remotes configured. Commit kept locally."
    exit 0
fi

heading "Push $branch → ${remotes//$'\n'/, }"
if ! gum confirm --default=false --affirmative "Push" --negative "Keep local" "Push this branch to all remotes?"; then
    gum style --faint "Commit kept locally."
    exit 0
fi

# Only one remote should become the upstream of a new branch.
upstream=
if [[ -z $(git for-each-ref --format='%(upstream)' "refs/heads/$branch") ]]; then
    upstream=$(git for-each-ref --format='%(push:remotename)' "refs/heads/$branch")
    upstream=${upstream:-origin}
    if ! git remote get-url -- "$upstream" >/dev/null 2>&1; then
        upstream=${remotes%%$'\n'*}
    fi
fi

failed=()
while IFS= read -r remote <&3; do
    args=(-- "$remote" "refs/heads/$branch:refs/heads/$branch")
    if [[ $remote == "$upstream" ]]; then
        args=(--set-upstream "${args[@]}")
    fi
    git push "${args[@]}" || failed+=("$remote")
done 3<<< "$remotes"

if (( ${#failed[@]} )); then
    fail "Failed to push to ${failed[*]}."
fi
