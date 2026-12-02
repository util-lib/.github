#!/bin/sh
# Sync every fork in the organization with its upstream (default branch).
# Usage: scripts/sync-forks.sh          (ORG defaults to util-lib; DRY_RUN=1 only prints)
set -u
ORG="${ORG:-util-lib}"

gh api "orgs/$ORG" --silent 2>/dev/null || { echo "Organization '$ORG' not found or not accessible." >&2; exit 1; }

failed=""
for repo in $(gh repo list "$ORG" --fork --limit 1000 --json nameWithOwner -q '.[].nameWithOwner'); do
    if [ "${DRY_RUN:-0}" = 1 ]; then echo "would sync  $repo"; continue; fi
    if gh repo sync "$repo" >/dev/null 2>&1; then
        echo "synced  $repo"
    else
        echo "FAILED  $repo"
        failed="$failed $repo"
    fi
done

if [ -n "$failed" ]; then
    echo "Not synced (fork has its own commits that conflict, or an error):$failed" >&2
    exit 1
fi
