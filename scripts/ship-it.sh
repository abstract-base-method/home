branch=$(git branch --show-current)
[[ -n $branch ]] || fail "Switch to a branch before shipping."
prep-ship

remote=$(git for-each-ref --format='%(push:remotename)' "refs/heads/$branch")
remote=${remote:-$(default_remote)}
heading "Push $branch → $remote/$branch"
if gum confirm --default=false --affirmative "Push" --negative "Keep local" "Push this branch?"; then
    options=()
    if ! git rev-parse --verify --quiet '@{upstream}' >/dev/null; then
        options+=(--set-upstream)
    fi
    git push "${options[@]}" "$remote" "refs/heads/$branch:refs/heads/$branch"
else
    gum style --faint "Commit kept locally."
fi
