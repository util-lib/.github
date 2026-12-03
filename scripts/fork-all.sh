#!/bin/sh
# Fork every repo listed in repos.txt into the organization, skipping ones already forked.
# A line may give a fork name after the repo: "LibreOffice/core libreoffice-core".
# Usage: scripts/fork-all.sh            (ORG defaults to util-lib; DRY_RUN=1 only prints)
set -eu
ORG="${ORG:-util-lib}"
LIST="$(dirname "$0")/repos.txt"

gh api "orgs/$ORG" --silent 2>/dev/null || { echo "Organization '$ORG' not found or not accessible." >&2; exit 1; }
# Upstreams already forked into the org (owner/name), so renamed forks are recognized too.
# Lowercased here and below instead of grep -i, which aborts in Git for Windows' grep.
existing=$(gh repo list "$ORG" --fork --limit 1000 --json parent -q '.[].parent | "\(.owner.login)/\(.name)"' | tr 'A-Z' 'a-z')

grep -v -e '^#' -e '^[[:space:]]*$' "$LIST" | tr -d '\r' | while read -r repo forkname; do
    name=${forkname:-${repo#*/}}
    key=$(printf '%s' "$repo" | tr 'A-Z' 'a-z')
    if printf '%s\n' "$existing" | grep -qxF "$key"; then
        echo "skip  $repo (already in $ORG)"
        continue
    fi
    echo "fork  $repo -> $ORG/$name"
    [ "${DRY_RUN:-0}" = 1 ] || gh repo fork "$repo" --org "$ORG" --fork-name "$name" --clone=false --default-branch-only
done
