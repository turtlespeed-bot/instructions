#!/usr/bin/env bash
# <Guide title>, section 1: <section title>.
#
# What it does, in one or two lines. Safe to run again. Say if it needs sudo.
#
# Usage:
#   ./01-first-section.sh --host <host-ip> [--port 1234]
set -euo pipefail

host="" port="1234"
usage() { awk 'NR>1 && /^#/ { sub(/^# ?/, ""); print; next } NR>1 { exit }' "$0"; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --host) host="$2"; shift 2 ;;
    --port) port="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done
if [[ -z "$host" ]]; then usage; exit 2; fi

echo "Doing the thing on $host:$port ..."
# ...
echo "PASS  done. Next: section 2."
