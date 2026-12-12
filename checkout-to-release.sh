#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$SCRIPT_DIR" || exit

if [ -z "$1" ]; then
    echo "Please provide a version argument."
    echo "Usage: $0 <version>"
    exit 1
fi

TAG="$1"
if [[ "$TAG" != RELEASE-* ]]; then
    TAG="RELEASE-${TAG}"
fi


if ! git -C "$SCRIPT_DIR/repos/unikraft" tag | grep -qx "$TAG"; then
    echo "Warning: '$TAG' is not in the known release list; attempting checkout anyway."
    echo "Known releases:"
    git -C "$SCRIPT_DIR/repos/unikraft" tag --sort=-creatordate
fi

# Empty libs/ or apps/ directories expand to nothing instead of the literal glob.
shopt -s nullglob
failed=0

for d in "$SCRIPT_DIR"/repos/libs/* "$SCRIPT_DIR"/repos/apps/* "$SCRIPT_DIR"/repos/unikraft; do
    if [ -d "$d" ]; then
        (
            cd "$d" || exit 1
            if ! git fetch --tags --quiet; then
                echo "Failed to fetch tags for $d" >&2
                exit 1
            fi

            # Check if tag exists locally or on remote
            if git rev-parse "$TAG" >/dev/null 2>&1; then
                if ! git checkout "$TAG" --quiet; then
                    echo "Failed to check out $TAG for $d" >&2
                    exit 1
                fi
                echo "Checked out $TAG for $d"
            else
                MATCH_TAG=$( (git tag -l "RELEASE-*"; echo "$TAG") \
                    | sort -u -V \
                    | awk -v t="$TAG" '$0 == t { print prev; exit } { prev = $0 }' )
                if [ -z "$MATCH_TAG" ]; then
                    MATCH_TAG=$(git tag -l "RELEASE-*" --sort=-creatordate | head -n 1)
                fi
                if [ -n "$MATCH_TAG" ]; then
                    if ! git checkout "$MATCH_TAG" --quiet; then
                        echo "Failed to check out $MATCH_TAG for $d" >&2
                        exit 1
                    fi
                    echo "Checked out fallback latest tag: $MATCH_TAG for $d"
                else
                    echo "No tags found in repository at $d. Skipping."
                fi
            fi
        ) || failed=1
    else
        echo "Directory $d does not exist. Run ./setup.sh first."
    fi
done

exit "$failed"
