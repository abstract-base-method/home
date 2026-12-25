#!/bin/sh
set -eu

profile=${XDG_CONFIG_HOME:-"$HOME/.config"}/nvim-home

# Check both files before copying either. Never import from a stale generation
# over newer pins in the checkout.
for name in lazy-lock.json lazyvim.json; do
  if [ ! -f "$profile/$name" ] || [ ! -f "$profile/pins/$name" ]; then
    echo "Missing $name in $profile. Run make install first." >&2
    exit 1
  fi
  if ! cmp -s "$profile/$name" "nvim/$name" &&
     ! cmp -s "$profile/pins/$name" "nvim/$name"; then
    echo "Review nvim/$name against $profile/$name before importing. The checkout differs from the active generation." >&2
    exit 1
  fi
done

if ! jq -e '
  .["lazy.nvim"] and .LazyVim and
  all(.[]; (.commit | test("^[0-9a-f]{40}$")) and (.branch | type == "string"))
' "$profile/lazy-lock.json" >/dev/null ||
   ! jq -e '.extras | type == "array"' "$profile/lazyvim.json" >/dev/null; then
  echo "Invalid Lazy lockfile or LazyVim settings in $profile. No files copied." >&2
  exit 1
fi

cp "$profile/lazy-lock.json" "$profile/lazyvim.json" nvim/
git diff -- nvim/lazy-lock.json nvim/lazyvim.json
