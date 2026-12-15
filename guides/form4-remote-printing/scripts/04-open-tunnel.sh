#!/usr/bin/env bash
# Form 4 remote printing setup, section 4 (step 4): open the SSH tunnel.
#
# Forwards Ubuntu's localhost:44388 to PreFormServer on the laptop and stays in
# the foreground; leave the terminal open, Ctrl+C closes the tunnel.
# The forward comes from the LocalForward line of the Host alias that
# 04-setup-ssh-client.sh wrote; --port only sets which port is checked first.
# No sudo needed.
#
# Usage:
#   ./04-open-tunnel.sh [--alias formlabs-laptop] [--port 44388] [--autossh]
#     --autossh   reconnect automatically after sleep or Wi-Fi drops (sudo apt install autossh)
set -euo pipefail

alias_name="formlabs-laptop" port="44388" use_autossh=0
usage() { awk 'NR>1 && /^#/ { sub(/^# ?/, ""); print; next } NR>1 { exit }' "$0"; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --alias) alias_name="$2"; shift 2 ;;
    --port) port="$2"; shift 2 ;;
    --autossh) use_autossh=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done

if ss -ltn "sport = :$port" | grep -q LISTEN; then
  echo "Port $port is already in use on Ubuntu (an old tunnel?):"
  ss -ltnp "sport = :$port" || true
  echo "Close it (pkill -f 'ssh -N') and run this again."
  exit 1
fi

echo "Opening tunnel via $alias_name (localhost:$port -> laptop). Ctrl+C to close."
echo "In another terminal: ./05-verify.sh"
if [[ $use_autossh -eq 1 ]]; then
  command -v autossh >/dev/null || { echo "autossh not installed: sudo apt install autossh"; exit 1; }
  exec autossh -M 0 -N -o ServerAliveCountMax=3 "$alias_name"
else
  exec ssh -N "$alias_name"
fi
