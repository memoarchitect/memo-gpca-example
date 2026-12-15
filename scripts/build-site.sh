#!/usr/bin/env bash
# Build the static MEMO dashboard site for GitHub Pages into _site/ (or the folder given):
#
#   index.html    MEMO-styled static dashboard
#   architect/    Read-only MEMO Architect (standalone)
#   viewer/       Dedicated companion book viewer
#   repl/         Static browser-side SysML Query REPL
#
# MEMO_ARCHITECT is the memo-architect command to run; the default is the one on PATH.
set -euo pipefail
cd "$(dirname "$0")/.."

out="${1:-_site}"
rm -rf "$out" && mkdir -p "$out" && out="$(cd "$out" && pwd)"
architect="${MEMO_ARCHITECT:-memo-architect}"
export MEMO_TOOLCHAIN_COMPILER=sysml-toolkit

$architect site \
  --output "$out" \
  --title "GPCA Infusion Pump" \
  --subtitle "Complete MEMO reference model of a generic patient-controlled analgesia infusion pump: clinical workflows, ISO 14971 risk chain, architecture, requirements, and verification." \
  --repo "https://github.com/memoarchitect/memo-gpca-example" \
  .
