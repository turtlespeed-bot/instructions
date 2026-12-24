#!/usr/bin/env bash
# Website setup with Claude, GitHub and Cloudflare Pages, section 9:
# check that a private address is locked: opened without signing in, it must send
# the visitor to the Cloudflare Access login and must not return the page itself.
#
# Runs anywhere with curl. It only reads; it changes nothing. No sudo needed.
#
# Usage:
#   ./09-check-private.sh --url <https://domain/office/> [--url <another address> ...]
#     --url   an address that should be private (required; repeat it for each domain, page and data file)
#
# Example:
#   ./09-check-private.sh --url https://<domain>/office/ --url https://<domain>/office/data/costs.json
set -euo pipefail

urls=()
usage() { awk 'NR>1 && /^#/ { sub(/^# ?/, ""); print; next } NR>1 { exit }' "$0"; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --url) urls+=("$2"); shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done
if [[ ${#urls[@]} -eq 0 ]]; then
  echo "Missing --url" >&2
  usage
  exit 2
fi

failed=0
for url in "${urls[@]}"; do
  # No -L: the first answer is what matters. A random query asks for a fresh copy, not a cached one.
  answer=$(curl -sS --max-time 20 -o /dev/null -w '%{http_code} %{redirect_url}' "${url}?check=${RANDOM}") || {
    echo "FAIL  no answer from $url"
    failed=1
    continue
  }
  status=${answer%% *}
  target=${answer#* }
  if [[ "$status" =~ ^30[1237]$ && "$target" == *cloudflareaccess.com* ]]; then
    echo "PASS  $url asks for the login"
  elif [[ "$status" == "404" ]]; then
    echo "PASS  $url answers not found (right for a .pages.dev address)"
  else
    echo "FAIL  $url answered HTTP $status without a login: it is open"
    failed=1
  fi
done

if (( failed )); then
  echo "NEXT  see section 9 and Troubleshooting in the guide: the application may not be saved, or the path may be wrong."
  exit 1
fi
echo "PASS  every address is locked"
