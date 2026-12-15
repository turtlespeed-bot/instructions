#!/usr/bin/env bash
# Form 4 remote printing setup, section 4 (steps 1-3): Ubuntu SSH client.
#
# Creates ~/.ssh/id_ed25519 if missing, prints the public key to install on the
# laptop, adds a "formlabs-laptop" Host block to ~/.ssh/config (only if missing),
# and tests the login. No sudo needed. Safe to run again.
#
# Usage:
#   ./04-setup-ssh-client.sh --host <laptop-ip> --user <windows-user> [--alias formlabs-laptop] [--port 44388]
set -euo pipefail

host="" user="" alias_name="formlabs-laptop" port="44388"
usage() { awk 'NR>1 && /^#/ { sub(/^# ?/, ""); print; next } NR>1 { exit }' "$0"; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --host) host="$2"; shift 2 ;;
    --user) user="$2"; shift 2 ;;
    --alias) alias_name="$2"; shift 2 ;;
    --port) port="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done
if [[ -z "$host" || -z "$user" ]]; then usage; exit 2; fi

key="$HOME/.ssh/id_ed25519"
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
if [[ ! -f "$key" ]]; then
  echo "Creating SSH key $key (a passphrase is optional)."
  ssh-keygen -t ed25519 -f "$key"
else
  echo "Using existing key $key."
fi

echo
echo "Public key to install on the laptop (section 3, 03-install-ssh-key.ps1 -PublicKey \"...\"):"
echo
cat "$key.pub"
echo

config="$HOME/.ssh/config"
touch "$config" && chmod 600 "$config"
if grep -qE "^Host[[:space:]]+${alias_name}([[:space:]]|$)" "$config"; then
  echo "$config already has 'Host $alias_name'; leaving it as is."
else
  cat >> "$config" <<CONF

Host $alias_name
    HostName $host
    User $user
    IdentityFile ~/.ssh/id_ed25519
    LocalForward $port localhost:$port
    ServerAliveInterval 30
    ExitOnForwardFailure yes
CONF
  echo "Added 'Host $alias_name' to ~/.ssh/config."
fi

echo
read -r -p "Key installed on the laptop? Test the login now [y/N] " answer
if [[ "${answer,,}" == "y" ]]; then
  if ssh -o BatchMode=yes -o ConnectTimeout=10 -o ClearAllForwardings=yes "$alias_name" "echo ok" >/dev/null; then
    echo "PASS  key login to $alias_name works. Next: ./04-open-tunnel.sh"
  else
    echo "FAIL  key login failed. Timeout: check the laptop network is Private (troubleshoot-ssh.ps1)."
    echo "      Password prompt or 'Permission denied': check the key file and icacls (section 3)."
    exit 1
  fi
fi
