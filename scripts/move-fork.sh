#!/bin/sh
# Transfer forks from your personal account into the organization (keeps fork link and history).
# Usage: scripts/move-fork.sh craft-launcher hatchzip ...   (ORG defaults to util-lib; DRY_RUN=1 only prints)
set -eu
ORG="${ORG:-util-lib}"
USER_LOGIN=$(gh api user -q .login)
[ $# -gt 0 ] || { echo "Usage: $0 <repo-name>..." >&2; exit 1; }

gh api "orgs/$ORG" --silent 2>/dev/null || { echo "Organization '$ORG' not found or not accessible." >&2; exit 1; }

for name in "$@"; do
    echo "move  $USER_LOGIN/$name -> $ORG/$name"
    [ "${DRY_RUN:-0}" = 1 ] || gh api -X POST "repos/$USER_LOGIN/$name/transfer" -f new_owner="$ORG" --silent
done
