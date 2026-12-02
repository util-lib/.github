#!/bin/sh
# Fork every repo listed in repos.txt into the organization, skipping ones already forked.
# Usage: scripts/fork-all.sh            (ORG defaults to util-lib; DRY_RUN=1 only prints)
set -eu
ORG="${ORG:-util-lib}"
LIST="$(dirname "$0")/repos.txt"

gh api "orgs/$ORG" --silent 2>/dev/null || { echo "Organization '$ORG' not found or not accessible." >&2; exit 1; }
existing=$(gh repo list "$ORG" --limit 1000 --json name -q '.[].name')

grep -v -e '^#' -e '^[[:space:]]*$' "$LIST" | while read -r repo; do
    name=${repo#*/}
    if printf '%s\n' "$existing" | grep -qxF "$name"; then
        echo "skip  $repo (already in $ORG)"
        continue
    fi
    echo "fork  $repo -> $ORG/$name"
    [ "${DRY_RUN:-0}" = 1 ] || gh repo fork "$repo" --org "$ORG" --clone=false --default-branch-only
done
