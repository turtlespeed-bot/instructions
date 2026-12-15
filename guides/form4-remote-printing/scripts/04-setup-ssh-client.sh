#!/usr/bin/env bash
# Form 4 remote printing setup, section 4 (steps 1-3): Ubuntu SSH client.
#
# Uses your existing SSH key if there is one (or the one given with --key), and
# only creates ~/.ssh/id_ed25519 when you have none. Prints the public key to
# install on the laptop, adds a Host block for the alias to ~/.ssh/config (only
# if missing) with IdentityFile + IdentitiesOnly so a key with any name is
# offered, and tests the login. No sudo needed. Safe to run again.
#
# --user is the WINDOWS account name (run `whoami` on the laptop; use the part
# after the backslash), not your Ubuntu username.
#
# Usage:
#   ./04-setup-ssh-client.sh --host <laptop-ip> --user <windows-user> [--key ~/.ssh/<key>] [--alias laptop] [--port 44388]
set -euo pipefail

host="" user="" key="" alias_name="laptop" port="44388"
usage() { awk 'NR>1 && /^#/ { sub(/^# ?/, ""); print; next } NR>1 { exit }' "$0"; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --host) host="$2"; shift 2 ;;
    --user) user="$2"; shift 2 ;;
    --key) key="$2"; shift 2 ;;
    --alias) alias_name="$2"; shift 2 ;;
    --port) port="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done
if [[ -z "$host" || -z "$user" ]]; then usage; exit 2; fi

mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"

# Pick the key: --key, else an existing key pair, else create id_ed25519.
if [[ -n "$key" ]]; then
  key="${key/#\~/$HOME}"
  [[ -f "$key" && -f "$key.pub" ]] || { echo "FAIL  $key or $key.pub not found."; exit 1; }
  echo "Using key $key."
elif [[ -f "$HOME/.ssh/id_ed25519" && -f "$HOME/.ssh/id_ed25519.pub" ]]; then
  key="$HOME/.ssh/id_ed25519"
  echo "Using existing key $key."
else
  existing=()
  for pub in "$HOME"/.ssh/*.pub; do
    [[ -f "$pub" && -f "${pub%.pub}" ]] && existing+=("${pub%.pub}")
  done
  if [[ ${#existing[@]} -eq 1 ]]; then
    key="${existing[0]}"
    echo "Using existing key $key."
  elif [[ ${#existing[@]} -gt 1 ]]; then
    echo "Several SSH keys found; pick the one installed on the laptop with --key:"
    printf '  %s\n' "${existing[@]}"
    exit 2
  else
    key="$HOME/.ssh/id_ed25519"
    echo "No SSH key found. Creating $key (a passphrase is optional)."
    ssh-keygen -t ed25519 -f "$key"
  fi
fi
key_in_config="${key/#$HOME/\~}"

echo
echo "Public key to install on the laptop (section 3, 03-install-ssh-key.ps1 -PublicKey \"...\"):"
echo
cat "$key.pub"
echo

config="$HOME/.ssh/config"
touch "$config" && chmod 600 "$config"
if grep -qE "^Host[[:space:]]+${alias_name}([[:space:]]|$)" "$config"; then
  echo "$config already has 'Host $alias_name'; leaving it as is."
  if awk -v a="$alias_name" '$1=="Host"{in_block=($2==a)} in_block && /LocalForward/ && /localhost:/' "$config" | grep -q .; then
    echo "WARN  its LocalForward points at localhost. Change it to 127.0.0.1:$port:"
    echo "      Windows can resolve localhost to IPv6, and curl then gets 'Empty reply from server'."
  fi
else
  cat >> "$config" <<CONF

Host $alias_name
    HostName $host
    User $user
    IdentityFile $key_in_config
    IdentitiesOnly yes
    LocalForward $port 127.0.0.1:$port
    ServerAliveInterval 30
    ExitOnForwardFailure yes
CONF
  echo "Added 'Host $alias_name' to ~/.ssh/config."
fi

echo
read -r -p "Key installed on the laptop? Test the login now [y/N] " answer
if [[ "${answer,,}" == "y" ]]; then
  if ssh -o BatchMode=yes -o ConnectTimeout=10 -o ClearAllForwardings=yes "$alias_name" "echo ok" >/dev/null; then
    echo "PASS  key login to $alias_name works. Next: ./04-open-tunnel.sh --alias $alias_name"
  else
    echo "FAIL  key login failed."
    echo "      Timeout: check the laptop network is Private (troubleshoot-ssh.ps1)."
    echo "      'Permission denied (publickey,...)': check --user is the Windows account name"
    echo "      (whoami on the laptop), then the key file and icacls (section 3)."
    exit 1
  fi
fi
