#!/usr/bin/env bash
# Website setup with Claude, GitHub and Cloudflare Pages, section 7:
# check that the site is live and, optionally, that a change has been published.
#
# Runs anywhere with curl. It only reads the page; it changes nothing. No sudo needed.
#
# Usage:
#   ./07-check-live.sh --url <https://domain/path> [--expect "<text>"] [--wait <seconds>]
#     --url      page to check (required)
#     --expect   text that should appear in the page, such as a phrase from the change
#     --wait     keep retrying for up to this many seconds (default 0: check once)
#
# Example:
#   ./07-check-live.sh --url https://<domain>/shop/ --expect "New arrivals" --wait 120
set -euo pipefail

url="" expect="" wait_s="0"
usage() { awk 'NR>1 && /^#/ { sub(/^# ?/, ""); print; next } NR>1 { exit }' "$0"; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --url) url="$2"; shift 2 ;;
    --expect) expect="$2"; shift 2 ;;
    --wait) wait_s="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done

if [[ -z "$url" ]]; then
  echo "Missing --url" >&2
  usage
  exit 2
fi
if ! [[ "$wait_s" =~ ^[0-9]+$ ]]; then
  echo "--wait must be a whole number of seconds" >&2
  exit 2
fi

body=$(mktemp)
trap 'rm -f "$body"' EXIT

check_once() {
  local status
  # A cache-busting header asks Cloudflare and any proxy for a fresh copy.
  status=$(curl -sS -L --max-time 20 -H "Cache-Control: no-cache" -o "$body" -w '%{http_code}' "$url") || {
    reason="no answer from $url"
    return 1
  }
  if [[ "$status" != "200" ]]; then
    reason="$url answered HTTP $status"
    return 1
  fi
  if [[ -n "$expect" ]] && ! grep -qF -- "$expect" "$body"; then
    reason="page is up, but the text \"$expect\" is not on it yet"
    return 1
  fi
  return 0
}

deadline=$((SECONDS + wait_s))
reason=""
until check_once; do
  if (( SECONDS >= deadline )); then
    echo "FAIL  $reason"
    echo "NEXT  check the latest deployment in the Cloudflare Pages project, then see Troubleshooting in the guide."
    exit 1
  fi
  echo "INFO  $reason; retrying in 10 s ..."
  sleep 10
done

echo "PASS  $url answered HTTP 200"
if [[ -n "$expect" ]]; then
  echo "PASS  found \"$expect\" on the page"
fi
