#!/usr/bin/env bash
# Build the site GitHub Pages serves for this repository, into _site/ (or the folder given):
#
#   index.html    links to the two below
#   architect/    the model in MEMO Architect, read-only
#   viewer/       the model in the MEMO viewer
#
# Each is a folder of its own, so each can change without the other.
# MEMO_ARCHITECT is the memo-architect command to run; the default is the one on PATH.
set -euo pipefail
cd "$(dirname "$0")/.."

out="${1:-_site}"
rm -rf "$out" && mkdir -p "$out" && out="$(cd "$out" && pwd)"
architect="${MEMO_ARCHITECT:-memo-architect}"
export MEMO_TOOLCHAIN_COMPILER=sysml-toolkit

$architect build --standalone --output "$out/architect"
$architect view --output "$out/viewer" .
cp pages/index.html "$out/index.html"
