#!/usr/bin/env bash
# Form 4 remote printing setup, section 6: connect solidcraft and Claude.
# NOT TESTED YET. Run it step by step the first time and report what happens.
#
# Mounts the laptop's C:\PreFormJobs at ~/preform-jobs over SSHFS, then registers
# the formlabs-local-mcp connector in Claude Code (user scope) pointed at the
# tunnel, with preparation tools only (no printing). Needs sudo for apt.
# Create C:\PreFormJobs on the laptop first.
#
# Usage:
#   ./06-connect-solidcraft.sh [--alias formlabs-laptop] [--port 44388] [--mount ~/preform-jobs] [--tools prep|all]
set -euo pipefail

alias_name="formlabs-laptop" port="44388" mount_dir="$HOME/preform-jobs" tools="prep"
remote_dir="C:/PreFormJobs" mcp_version="1.1.3"
usage() { awk 'NR>1 && /^#/ { sub(/^# ?/, ""); print; next } NR>1 { exit }' "$0"; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --alias) alias_name="$2"; shift 2 ;;
    --port) port="$2"; shift 2 ;;
    --mount) mount_dir="$2"; shift 2 ;;
    --tools) tools="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done

command -v sshfs >/dev/null || sudo apt install -y sshfs
command -v claude >/dev/null || { echo "Claude Code CLI not found on PATH."; exit 1; }

mkdir -p "$mount_dir"
if mountpoint -q "$mount_dir"; then
  echo "$mount_dir is already mounted."
else
  sshfs -o reconnect,ServerAliveInterval=15 "$alias_name:/$remote_dir" "$mount_dir"
  echo "Mounted $alias_name:/$remote_dir at $mount_dir."
fi

if claude mcp get formlabs >/dev/null 2>&1; then
  echo "A 'formlabs' connector already exists; remove it first to change it: claude mcp remove formlabs --scope user"
else
  claude mcp add --scope user --transport stdio \
    --env "PREFORM_SERVER_URL=http://localhost:$port" \
    --env PREFORM_SPAWN=0 \
    --env PREFORM_SERVER_PATH_STYLE=native \
    --env "PREFORM_PATH_MAP=$mount_dir=$remote_dir" \
    --env "FORMLABS_ALLOWED_PATHS=$mount_dir" \
    --env "FORMLABS_TOOLS=$tools" \
    formlabs -- npx -y "formlabs-local-mcp@$mcp_version"
  echo "Registered the 'formlabs' connector with FORMLABS_TOOLS=$tools."
fi

echo
echo "Next: keep the tunnel open, start a new Claude Code session, and ask it to"
echo "prepare an STL from $mount_dir and save a .form for review in PreForm."
