#!/usr/bin/env bash
# Checks out the upstream pinned in upstream.json into .upstream/src (shallow, with submodules).
set -euo pipefail
repository=$(jq -r .repository upstream.json)
ref=$(jq -r '.tag // .revision' upstream.json)
rm -rf .upstream/src && mkdir -p .upstream/src
git -C .upstream/src init -q
git -C .upstream/src fetch -q --depth 1 "$repository" "$ref"
git -C .upstream/src checkout -q FETCH_HEAD
git -C .upstream/src submodule update -q --init --recursive --depth 1
