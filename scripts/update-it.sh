root=$(git rev-parse --show-toplevel)
cd "$root"
start=$(git branch --show-current)
[[ -n $start ]] || fail "Switch to a branch before updating."
if ! git diff --quiet || ! git diff --cached --quiet; then
    fail "Commit or stash tracked changes before updating."
fi

remote=$(default_remote)
if ref=$(git symbolic-ref --quiet "refs/remotes/$remote/HEAD"); then
    primary=${ref#"refs/remotes/$remote/"}
else
    for primary in main master; do
        if git show-ref --verify --quiet "refs/heads/$primary" ||
            git show-ref --verify --quiet "refs/remotes/$remote/$primary"; then
            break
        fi
        primary=
    done
    [[ -n $primary ]] || fail "Cannot identify the primary branch. Run git remote set-head $remote -a."
fi

heading "Update $primary"
if [[ $start != "$primary" ]]; then
    git switch "$primary"
    trap 'git switch "$start"' EXIT
fi

if git rev-parse --verify --quiet '@{upstream}' >/dev/null; then
    git pull --ff-only
else
    git pull --ff-only "$remote" "$primary"
fi

if [[ $start != "$primary" ]]; then
    trap - EXIT
    git switch "$start"
    heading "Rebase $start onto $primary"
    git rebase "$primary"
fi
