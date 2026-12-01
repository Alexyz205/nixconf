# SSH

`modules/platform/ssh.nix` owns the client config (`~/.ssh/config`) and the
key-only OpenSSH server. LAN hosts are declared there; hosts that are not on
the home network are reached through a bastion or a generated fragment outside
this repository.

## Client defaults

`Host *` sets, among others:

- `IdentitiesOnly=yes`, the agent socket from `services.ssh-agent`
  (OpenSSH's default `SSH_AUTH_SOCK`), `AddKeysToAgent=yes`, the software key
  and the personal YubiKey resident key (from `modules.yubikey`).
- `ControlMaster=auto`, `ControlPath=~/.ssh/cm/%C`, `ControlPersist=10m`:
  one handshake/touch, then reuse for 10 minutes.
- `ForwardAgent=no`, `ForwardX11=no`, `Compression=no`,
  `HashKnownHosts=yes`, `StrictHostKeyChecking=ask`, `UpdateHostKeys=yes`,
  `ConnectTimeout=10`, `ServerAliveInterval=30`.

`ssh -O exit <host>` drops a stale multiplexing master socket.

## Agent forwarding

`services.ssh-agent` runs the local agent; `AddKeysToAgent=yes` loads a key
handle into it on first use. Forwarding is off by default and enabled only for
trusted hosts: `workstation`, `nas`/`backup-nas`, `pve`/`proxmox`.

```bash
ssh workstation 'echo $SSH_AUTH_SOCK; ssh-add -l'  # forwarded socket + keys
ssh -G nas | grep -i forwardagent                  # forwardagent yes
ssh -G github.com | grep -i forwardagent           # forwardagent no
```

The FIDO2 resident key stays on the YubiKey, so signing an onward connection
from the remote host touches the key on this machine. Load the handles after
`ssh-keygen -K` if the agent is empty:

```bash
ssh-add ~/.ssh/id_ed25519 ~/.ssh/id_ed25519_sk_rk_alexis-perso
```

Do not add `ForwardAgent yes` to `Host *`: any user or root on a compromised
remote host could then authenticate as you through the forwarded socket. Prefer
`ProxyJump` when you only need to reach a host through a bastion.

## Personal YubiKey key

The personal YubiKey carries a resident FIDO2 SSH key
(`id_ed25519_sk_rk_alexis-perso`). Generate it once with the key inserted:

```bash
ssh-keygen -t ed25519-sk -O resident -O application=ssh:alexis-perso \
  -C "yubikey-alexis-perso" -f ~/.ssh/id_ed25519_sk_rk_alexis-perso
cp ~/.ssh/id_ed25519_sk_rk_alexis-perso.pub config/ssh/
```

Commit only the `.pub`. On every machine, `cd ~/.ssh && ssh-keygen -K`
downloads the resident handles present on the inserted key; `modules.yubikey`
ships the public key and adds it to `IdentityFile`.

## Per-machine software key

The YubiKey resident handle only works on a host where the key is inserted, so
a machine without a USB port (or a fallback when the handle is missing) uses a
software Ed25519 key. Generate it once per machine with a passphrase:

```bash
ssh-keygen -t ed25519 -a 100 -C "alexis@macbook" -f ~/.ssh/id_ed25519_macbook
install -m 644 ~/.ssh/id_ed25519_macbook.pub config/ssh/macbook.pub
```

Commit only the `.pub`. Every host authorizes `config/ssh/macbook.pub` through
`modules.users` (guarded by `pathExists` and trimmed, like `iphone.pub`), so one
file covers the fleet. The client registers it with `modules.ssh.identityFiles`
(the macbook adds `~/.ssh/id_ed25519_macbook`).

## Server side

`modules.ssh` (NixOS) enables OpenSSH with password and keyboard-interactive
auth disabled, root login disabled, and fail2ban. Hosts authorize the personal
YubiKey resident key for their local user through `modules.users.authorizedKeys`.
