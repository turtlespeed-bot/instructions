#!/usr/bin/env bash
# Form 4 remote printing setup, section 5: verify it works.
#
# Runs on Ubuntu with the tunnel open and PreFormServer showing READY FOR INPUT.
# Checks, in order: server answers, API version, printer discovery, printer list.
# Prints nothing to the printer. No sudo needed.
#
# Usage:
#   ./05-verify.sh [--port 44388] [--printer-ip <printer-ip>]
#     --printer-ip   discover at this IP if network discovery finds nothing
set -euo pipefail

port="44388" printer_ip=""
usage() { awk 'NR>1 && /^#/ { sub(/^# ?/, ""); print; next } NR>1 { exit }' "$0"; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --port) port="$2"; shift 2 ;;
    --printer-ip) printer_ip="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done

base="http://127.0.0.1:$port"
pass() { echo "PASS  $*"; }
is_json() { [[ "${1:0:1}" == "[" || "${1:0:1}" == "{" ]]; }
fail() { echo "FAIL  $*"; exit 1; }

# 1. Server answers on a real endpoint (the bare / is not a reliable check).
#    Legacy paths first, then /v1/ for newer servers.
prefix=""
if out=$(curl -fsS --max-time 10 "$base/devices/" 2>&1) && is_json "$out"; then
  pass "server answers at $base/devices/"
elif out=$(curl -fsS --max-time 10 "$base/v1/devices/" 2>&1) && is_json "$out"; then
  prefix="/v1"
  pass "server answers at $base/v1/devices/ (API v1 paths)"
else
  echo "      $out"
  if grep -qi "empty reply" <<<"$out"; then
    fail "empty reply: the tunnel forwards to localhost on the laptop. Use 127.0.0.1 (ssh -N -L $port:127.0.0.1:$port <alias>)"
  fi
  fail "no answer at $base. Is the tunnel open (04-open-tunnel.sh) and PreFormServer READY FOR INPUT?"
fi

# 2. Server version (informational)
if ver=$(curl -sS --max-time 10 "$base$prefix/" 2>/dev/null); then
  echo "INFO  $base$prefix/ says: $ver"
fi

# 3. Discover the printer
if [[ -n "$printer_ip" ]]; then
  body=$(printf '{"ip_address": "%s", "timeout_seconds": 10}' "$printer_ip")
else
  body='{"timeout_seconds": 10}'
fi
echo "INFO  discovering printers (up to 10 s) ..."
if ! found=$(curl -fsS --max-time 30 -X POST "$base$prefix/discover-devices/" \
    -H "Content-Type: application/json" -d "$body"); then
  fail "discover-devices request failed (try the other API prefix, see Troubleshooting)"
fi
echo "      $found"

# 4. List printers that can print
if ! devices=$(curl -fsS --max-time 10 "$base$prefix/devices/?can_print=true"); then
  fail "devices request failed"
fi
if grep -qi 'form' <<<"$devices"; then
  pass "printer listed: $devices"
else
  fail "no printer listed: $devices. Wake the Form 4, check it is on the laptop's network, or pass --printer-ip"
fi

echo
echo "All checks passed. Next: the dry run in section 5, step 5 (save a .form and check it in PreForm)."
