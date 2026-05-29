#!/usr/bin/env bash
#
# Deploy a host to a target machine with nixos-anywhere.
#
# What it does, in order:
#   1. Verifies the tools it needs are on PATH (run inside `nix develop`).
#   2. Asks for the target ssh host and checks it is reachable.
#   3. Verifies .sops.yaml + secrets/secrets.yaml exist and that the local
#      age key can decrypt the secrets.
#   4. Generates hardware-configuration.nix from the target.
#   5. Stages the age private key for delivery to the target.
#   6. Runs nixos-anywhere. The LUKS passphrase is entered interactively
#      during disk formatting.
#

set -euo pipefail
shopt -s nocasematch

# Always operate from the repo root, wherever the script is invoked from.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

export NIX_CONFIG="experimental-features = nix-command flakes"

die() { echo "ERROR: $*" >&2; exit 1; }

if [ -z ${HOST+x} ]; then
  read -rp "Enter target host name: " HOST
fi
if ! grep -q "mkHost \"${HOST}\"" "flake.nix"; then
  echo
  die "${HOST} not found in flake.nix. Please enter a valid configuration."
fi

HOSTFILE="./hosts/${HOST}.nix"
HW_CONFIG="./hosts/${HOST}_hw-config.nix"
SOPS_CONFIG="./.sops.yaml"
SECRETS_FILE="./secrets/secrets.yaml"
AGE_KEY_FILE="${SOPS_AGE_KEY_FILE:-$HOME/.config/sops/age/keys.txt}"

# ============================================================
# 1. Required tooling
# ============================================================

for tool in nix ssh git sops grep sed; do
  command -v "$tool" >/dev/null 2>&1 \
    || die "'$tool' is not on PATH. Run this script inside 'nix develop'."
done

# ============================================================
# 2. Target host
# ============================================================

if [ -z ${SSH+x} ]; then
  read -rp "Enter target ssh host (user@ip, e.g. root@192.168.1.50): " SSH
fi
[[ -n "${SSH:-}" ]] || die "No ssh host given."

echo "Checking ssh connectivity to $SSH ..."
ssh -o ConnectTimeout=10 "$SSH" true \
  || die "Cannot ssh to '$SSH'. The target must be booted into a NixOS installer and reachable."

# ============================================================
# 3. Secrets preflight
# ============================================================

echo
echo "Verifying secrets ..."
[[ -f "$SOPS_CONFIG"  ]] || die "$SOPS_CONFIG is missing."
[[ -f "$SECRETS_FILE" ]] || die "$SECRETS_FILE is missing. Create it with: sops $SECRETS_FILE"
[[ -f "$AGE_KEY_FILE" ]] || die "age private key not found at $AGE_KEY_FILE (override with SOPS_AGE_KEY_FILE)."

# The key that gets shipped must be able to decrypt the committed secrets,
# otherwise sops-nix fails activation on first boot and the user ends up
# with no password (mutableUsers = false).
if ! SOPS_AGE_KEY_FILE="$AGE_KEY_FILE" sops --decrypt "$SECRETS_FILE" >/dev/null 2>&1; then
  die "The age key at $AGE_KEY_FILE cannot decrypt $SECRETS_FILE.
Its public recipient must be listed in $SOPS_CONFIG (re-key with 'sops updatekeys $SECRETS_FILE')."
fi
echo "OK: $SECRETS_FILE decrypts with $AGE_KEY_FILE"

read -rp "Have you confirmed ${SECRETS_FILE} contains all user passwords? (y/n) " CONFIRM
if ! [[ "${CONFIRM:-}" =~ ^(y|yes)$ ]]; then
  cat <<EOF

Run the following commands:
$ nix develop
$ sops secrets/secrets.yaml

Ensure the format is:

users:
    <user>:
        hashedPassword: # mkpasswd -m sha-512

and that a root password is set for remote deployment!

EOF
  die "Installation cancelled."
fi

# ============================================================
# 4. Hardware configuration
#
# Generated from the target so the initrd gets that machine's disk
# controller modules. Run on the live installer environment (which is
# NixOS and sees the same hardware as the installed system).
# ============================================================

read -rp "Have you confimed ${HOSTFILE} points to the correct target disk? (y/n) " CONFIRM
if ! [[ "${CONFIRM:-}" =~ ^(y|yes)$ ]]; then
  echo
  echo "Disks available on $SSH:"
  ssh "$SSH" 'lsblk -d -o NAME,SIZE,MODEL,TYPE'
  echo
  die "Installation cancelled."
fi

matches=$(
    grep -E 'disk[^=[:space:]]*[[:space:]]*=[[:space:]]*".*"' "$HOSTFILE" \
    | sed -E 's/.*=[[:space:]]*"([^"]*)".*/\1/'
)

if [[ -z "$matches" ]]; then
    echo "No matching disk entries found."
    exit 0
fi

echo
echo "WARNING: THIS WILL ERASE ALL DATA ON $SSH:${matches}. Are you sure you want to continue?"
echo

read -r -p "Type yes to confirm: " CONFIRM
if [[ "$CONFIRM" != "YES" ]]; then
    die "Confirmation failed. Exiting safely."
fi

echo
echo "Generating $HW_CONFIG from $SSH ..."
ssh "$SSH" 'command -v nixos-generate-config' >/dev/null 2>&1 \
  || die "nixos-generate-config not found on $SSH. Boot the target from a NixOS installer ISO."

ssh "$SSH" 'nixos-generate-config --show-hardware-config --no-filesystems' > "$HW_CONFIG"
[[ -s "$HW_CONFIG" ]] || die "Generated $HW_CONFIG is empty."

# Flake builds only see git-tracked content; stage the regenerated file so
# nixos-anywhere's build picks it up.
git add "$HW_CONFIG"
echo "Wrote and staged $HW_CONFIG"

# ============================================================
# 5. Stage the age private key and auto-unlock LUKS keyfile for the target
#
# flake.nix expects it at /persist/var/lib/sops-nix/key.txt. nixos-anywhere
# copies the contents of --extra-files into the new system's root.
# ============================================================

EXTRA_FILES="$(mktemp -d)"
trap 'rm -rf "$EXTRA_FILES"' EXIT
install -Dm600 "$AGE_KEY_FILE" "$EXTRA_FILES/persist/var/lib/sops-nix/key.txt"
echo "Staged age key -> /persist/var/lib/sops-nix/key.txt (mode 0600)"
install -Dm600 /dev/null "$EXTRA_FILES/boot/${HOST}-nixos.key"
echo "Generating random LUKS keyfile..."
dd bs=512 count=4 if=/dev/random of="$EXTRA_FILES/boot/${HOST}-nixos.key" iflag=fullblock
echo "Staged LUKS key -> /boot/${HOST}-nixos.key"

# ============================================================
# 6. Deploy
# ============================================================

echo
echo "============================================"
echo "Deploying #$HOST to $SSH"
echo "You will be prompted to set the LUKS passphrase during disk formatting."
echo "============================================"
echo

nix run github:nix-community/nixos-anywhere -- \
  --flake ".#${HOST}" \
  --extra-files "$EXTRA_FILES" \
  --disk-encryption-keys "/boot/${HOST}-nixos.key" "$EXTRA_FILES/boot/${HOST}-nixos.key" \
  --target-host "$SSH"

echo
echo "Done. On reboot, enter the LUKS passphrase you just set to unlock the disk."
