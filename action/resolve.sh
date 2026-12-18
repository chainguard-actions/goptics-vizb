#!/usr/bin/env bash
set -euo pipefail

# Mirror-published action: GITHUB_ACTION_REF names the mirror's ref, not an
# upstream release. Use the upstream release this mirror version was built from.
REF="v0.22.0"

if echo "$REF" | grep -qE '^v[0-9]+$'; then
  PREFIX="${REF#v}"
  TAG=$(git ls-remote --tags --refs --sort='-version:refname' \
    https://github.com/goptics/vizb "refs/tags/v${PREFIX}.*" |
    head -1 | sed 's|.*/||')
  if [ -z "$TAG" ]; then
    echo "::error::No release tags found for $REF"
    exit 1
  fi
else
  TAG="$REF"
fi

SAFE_TAG=$(printf '%s' "$TAG" | tr -d '\n\r')
echo "tag=$SAFE_TAG" >> "$GITHUB_OUTPUT"
