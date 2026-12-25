root=$(git rev-parse --show-toplevel)
cd "$root"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Use a private index so Git can count new files without touching staging.
index=$(git rev-parse --git-path index)
if [[ -f $index ]]; then
    cp "$index" "$tmp/index"
fi
export GIT_INDEX_FILE="$tmp/index"
git add -N --ignore-removal -- .

green=''
red=''
reset=''
if [[ -t 1 && -z ${NO_COLOR:-} ]]; then
    green=$(git config --get-color color.diff.new green)
    red=$(git config --get-color color.diff.old red)
    reset=$'\e[0m'
fi

changed=false
show_stats() {
    local title=$1 added removed file
    shift
    git -c core.quotePath=false diff --numstat "$@" > "$tmp/stats"
    [[ -s $tmp/stats ]] || return 0
    changed=true
    heading "$title"
    while IFS=$'\t' read -r added removed file; do
        if [[ $added == - ]]; then
            printf '  %15s  %s\n' binary "$file"
        else
            printf '  %s%7s %s%7s%s  %s\n' "$green" "+$added" "$red" "-$removed" "$reset" "$file"
        fi
    done < "$tmp/stats"
}

show_stats "Staged" --cached
show_stats "Unstaged" --no-renames --diff-filter=a
show_stats "New files" --no-renames --diff-filter=A
if [[ $changed == false ]]; then
    gum style --faint "No change"
fi
