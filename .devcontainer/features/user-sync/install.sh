#!/bin/bash
set -euo pipefail

USERNAME="${USERNAME:-alexis}"

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  ca-certificates \
  curl \
  git \
  passwd \
  sudo \
  xz-utils
rm -rf /var/lib/apt/lists/*

# updateRemoteUserUID can only remap one user. Remove every regular user (and
# any leftover regular group) so the host UID/GID cannot clash with another one.
getent passwd |
  awk -F: '($3 >= 1000) && ($3 < 60000) && ($1 != "nobody") {print $1}' |
  xargs -r -n 1 userdel -r || true
getent group |
  awk -F: '($3 >= 1000) && ($3 < 60000) && ($1 != "nogroup") && ($1 != "nobody") {print $1}' |
  xargs -r -n 1 groupdel || true

if [ "$USERNAME" != "root" ]; then
  existing_group="$(getent group 1000 | cut -d: -f1 || true)"
  if [ -n "$existing_group" ] && [ "$existing_group" != "$USERNAME" ]; then
    groupmod -n "$USERNAME" "$existing_group"
  elif [ -z "$existing_group" ]; then
    groupadd --gid 1000 "$USERNAME"
  fi

  useradd --shell /bin/bash --create-home --uid 1000 --gid 1000 "$USERNAME"

  install -d -m 0755 /etc/sudoers.d
  printf '%s ALL=(root) NOPASSWD:ALL\n' "$USERNAME" >"/etc/sudoers.d/$USERNAME"
  chmod 0440 "/etc/sudoers.d/$USERNAME"
  visudo -cf "/etc/sudoers.d/$USERNAME" >/dev/null

  if getent group sudo >/dev/null; then
    usermod -aG sudo "$USERNAME"
  fi
fi

# /nix is intentionally not created here: DevPod remaps the user after the image
# build, so scripts/install.sh creates it at runtime with the host UID/GID.
install -d -m 0755 /etc/nix
printf 'experimental-features = nix-command flakes\nbuild-users-group =\n' >/etc/nix/nix.conf
