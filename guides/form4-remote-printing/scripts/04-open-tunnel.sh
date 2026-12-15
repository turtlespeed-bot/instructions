#!/usr/bin/env bash
# Form 4 remote printing setup, section 4 (step 4): open the SSH tunnel.
#
# Forwards Ubuntu's 127.0.0.1:44388 to 127.0.0.1:44388 on the laptop (PreFormServer) and stays in
# the foreground; leave the terminal open, Ctrl+C closes the tunnel.
# The forward comes from the LocalForward line of the Host alias that
# 04-setup-ssh-client.sh wrote; --port only sets which port is checked first.
# No sudo needed.
#
# Usage:
#   ./04-open-tunnel.sh [--alias laptop] [--port 44388] [--autossh]
#     --autossh   reconnect automatically after sleep or Wi-Fi drops (sudo apt install autossh)
set -euo pipefail

alias_name="laptop" port="44388" use_autossh=0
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

# The laptop end must be 127.0.0.1, not localhost: Windows can resolve localhost
# to IPv6, where PreFormServer is not listening, and curl gets "Empty reply from server".
forwards=$(ssh -G "$alias_name" | awk '$1=="localforward"{print $2" "$3}')
if [[ -z "$forwards" ]]; then
  echo "No LocalForward for '$alias_name' in ~/.ssh/config. Run 04-setup-ssh-client.sh, or open it by hand:"
  echo "  ssh -N -L $port:127.0.0.1:$port $alias_name"
  exit 1
fi
if grep -q "localhost:" <<<"$forwards"; then
  echo "FAIL  ~/.ssh/config forwards to localhost ($forwards). Change that LocalForward line to:"
  echo "      LocalForward $port 127.0.0.1:$port"
  exit 1
fi

echo "Opening tunnel via $alias_name (127.0.0.1:$port -> laptop 127.0.0.1:$port). Ctrl+C to close."
echo "In another terminal: ./05-verify.sh"
if [[ $use_autossh -eq 1 ]]; then
  command -v autossh >/dev/null || { echo "autossh not installed: sudo apt install autossh"; exit 1; }
  exec autossh -M 0 -N -o ServerAliveCountMax=3 "$alias_name"
else
  exec ssh -N "$alias_name"
fi
