#!/usr/bin/env bash
# Prints the upstream MAJOR.MINOR[.PATCH] of the pinned tag, using VERSION_PATTERN from Scripts/build.env
# (an extended regex whose groups 1-3 are major, minor and optional patch).
set -euo pipefail
# shellcheck source=/dev/null
source Scripts/build.env
tag=$(jq -r .tag upstream.json)
[[ "$tag" =~ $VERSION_PATTERN ]] || { echo "error: tag '$tag' does not match $VERSION_PATTERN" >&2; exit 1; }
echo "${BASH_REMATCH[1]}.${BASH_REMATCH[2]}${BASH_REMATCH[3]:+.${BASH_REMATCH[3]}}"
