#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$SCRIPT_DIR" || exit

if [ $# -ne 1 ] || [ -z "$1" ]; then
    echo "Please provide exactly one version argument." >&2
    echo "Usage: $0 <version>" >&2
    exit 1
fi

TAG="$1"
if [[ "$TAG" != RELEASE-* ]]; then
    TAG="RELEASE-${TAG}"
fi

if [ ! -d "$SCRIPT_DIR/repos/unikraft" ]; then
    echo "Directory $SCRIPT_DIR/repos/unikraft does not exist. Run ./setup.sh first." >&2
    exit 1
fi

# Fetch first, so a release published since the last fetch is not reported as unknown.
if ! git -C "$SCRIPT_DIR/repos/unikraft" fetch --tags --quiet 2>/dev/null; then
    echo "Warning: failed to fetch tags for repos/unikraft; checking local tags only." >&2
fi
# An unknown version is most likely a typo or a partial version (0.21 instead of 0.21.0),
# which would otherwise silently fall back to an older release in every repository.
if ! git -C "$SCRIPT_DIR/repos/unikraft" show-ref --verify --quiet "refs/tags/$TAG"; then
    echo "Error: '$TAG' is not a Unikraft release. Known releases:" >&2
    git -C "$SCRIPT_DIR/repos/unikraft" tag -l "RELEASE-*" --sort=-v:refname >&2
    exit 1
fi

# Empty libs/ or apps/ directories expand to nothing instead of the literal glob.
shopt -s nullglob
fallbacks=()
skipped=()
failures=()

for d in "$SCRIPT_DIR"/repos/libs/* "$SCRIPT_DIR"/repos/apps/* "$SCRIPT_DIR"/repos/unikraft; do
    if [ -d "$d" ]; then
        # Subshell exit codes: 0 = exact tag, 1 = error, 2 = fell back to an older tag,
        # 3 = skipped (no RELEASE-* tags).
        (
            cd "$d" || exit 1
            # Offline is fine if the tags are already local; a missing tag fails below.
            if ! git fetch --tags --quiet 2>/dev/null; then
                echo "Warning: failed to fetch tags for $d; using local tags only." >&2
            fi

            # Only tags count: a local branch with the same name must not match.
            if git show-ref --verify --quiet "refs/tags/$TAG"; then
                if ! git checkout --quiet "refs/tags/$TAG"; then
                    echo "Failed to check out $TAG for $d" >&2
                    exit 1
                fi
                echo "Checked out $TAG for $d"
            else
                if [ -z "$(git tag -l "RELEASE-*")" ]; then
                    echo "No RELEASE-* tags found in repository at $d. Skipping."
                    exit 3
                fi
                MATCH_TAG=$( (git tag -l "RELEASE-*"; echo "$TAG") \
                    | sort -u -V \
                    | awk -v t="$TAG" '$0 == t { print prev; exit } { prev = $0 }' )
                if [ -z "$MATCH_TAG" ]; then
                    echo "$TAG not found in $d, and no older RELEASE-* tag exists. Skipping." >&2
                    exit 1
                fi
                if ! git checkout --quiet "refs/tags/$MATCH_TAG"; then
                    echo "Failed to check out $MATCH_TAG for $d" >&2
                    exit 1
                fi
                echo "$TAG not found in $d, checked out $MATCH_TAG (closest older)"
                exit 2
            fi
        )
        case $? in
            0) ;;
            2) fallbacks+=("$d") ;;
            3) skipped+=("$d") ;;
            *) failures+=("$d") ;;
        esac
    else
        echo "Directory $d does not exist. Run ./setup.sh first."
    fi
done

# Usage: summary <title> <repo>...; prints nothing when the list is empty.
summary() {
    [ $# -gt 1 ] || return 0
    echo
    echo "$1"
    shift
    printf '  %s\n' "$@"
}
summary "Repositories without $TAG, checked out at the closest older tag:" "${fallbacks[@]}"
summary "Repositories skipped (no RELEASE-* tags):" "${skipped[@]}"
summary "Repositories that failed:" "${failures[@]}"

[ "${#failures[@]}" -eq 0 ]
