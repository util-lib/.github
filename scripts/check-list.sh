#!/bin/sh
# Check that repos.txt and profile/README.md list exactly the forks in the organization.
# Exits 1 and prints the differences when they drift apart.
# Usage: scripts/check-list.sh            (ORG defaults to util-lib; needs gh with a token)
set -eu
ORG="${ORG:-util-lib}"
DIR="$(dirname "$0")"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# Lowercased with tr instead of grep -i, which aborts in Git for Windows' grep.
lower() { tr 'A-Z' 'a-z'; }

# repos.txt is compared by upstream (owner/name), so forks saved under another name still match.
gh repo list "$ORG" --fork --limit 1000 --json name,parent \
    -q '.[] | "\(.name) \(.parent.owner.login)/\(.parent.name)"' | lower > "$WORK/forks"
awk '{print $2}' "$WORK/forks" | sort > "$WORK/org-upstreams"
awk '{print $1}' "$WORK/forks" | sort > "$WORK/org-forks"
grep -v -e '^#' -e '^[[:space:]]*$' "$DIR/repos.txt" | tr -d '\r' | awk '{print $1}' | lower | sort > "$WORK/list-upstreams"
grep -o "](https://github.com/$ORG/[^)/]*)" "$DIR/../profile/README.md" | sed 's#.*/##; s#)$##' | lower | sort -u > "$WORK/readme-forks"

problems=0
report() { # $1 message, $2 file of names
    while read -r name; do
        echo "$1: $name"
        problems=$((problems + 1))
    done < "$2"
}
comm -23 "$WORK/org-upstreams" "$WORK/list-upstreams" > "$WORK/a"; report "missing from repos.txt" "$WORK/a"
comm -13 "$WORK/org-upstreams" "$WORK/list-upstreams" > "$WORK/b"; report "in repos.txt but not forked" "$WORK/b"
comm -23 "$WORK/org-forks" "$WORK/readme-forks" > "$WORK/c"; report "missing from profile/README.md" "$WORK/c"
comm -13 "$WORK/org-forks" "$WORK/readme-forks" > "$WORK/d"; report "in profile/README.md but not forked" "$WORK/d"

if [ "$problems" -gt 0 ]; then
    echo "$problems difference(s) between $ORG and its lists." >&2
    exit 1
fi
echo "OK: $(wc -l < "$WORK/org-forks" | tr -d ' ') forks in $ORG match repos.txt and profile/README.md."
