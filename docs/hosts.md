# Hosts, deploys and rollbacks

## Inventory

| Flake output                             | Type          | Tier / notes                                                                                                              |
| ---------------------------------------- | ------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `nixosConfigurations.workstation`        | NixOS desktop | `desktop` tier, disko + LUKS, NVIDIA, niri                                                                                |
| `nixosConfigurations.headless-worker`    | NixOS server  | `server` tier, disko + btrfs, systemd-networkd                                                                            |
| `nixosConfigurations.backup-nas`         | NixOS NAS     | WTR production layout: `base` tier + ZFS/NFSv4/SFTP/restic/snapshots/NUT; see `proxmox-infra/hardware/nas-build-plan.md`  |
| `nixosConfigurations.backup-nas-minimal` | NixOS NAS     | **Current test NAS** (`192.168.1.113`): ZFS/NFSv4/SFTP/restic with key-only root (no password); no base/home-manager tier |
| `nixosConfigurations.proxmox-vm`         | NixOS VM      | minimal (`nix`, `users`, `ssh`), qemu-guest + cloud-init                                                                  |
| `nixosConfigurations.installer-iso`      | USB ISO       | guided installer (`nixos-installer`)                                                                                      |
| `darwinConfigurations.macbook`           | nix-darwin    | Homebrew + Ghostty                                                                                                        |
| `homeConfigurations.*`                   | standalone HM | `alexis@linux`, `alexis@macos`, `alexis@server`, `alexis@container`                                                       |
| `deploy.nodes.headless-worker`           | deploy-rs     | push a locally built closure to the server                                                                                |

Hosts are composed from tiers defined in `modules/core/nixos.nix`: the tier
module imports each feature **and** enables it with `mkDefault`, so a host file
only lists deltas. Disable a tier feature with a plain `modules.<name>.enable =
false`, or override its settings (`modules.sops.useYubikey = false`).

`alexis@container` is the DevPod/devcontainer profile: the same shell, git and
editor tooling as a desktop, including yazi, but without the CI/security/
packaging groups. Yazi runs with `imageOpener` and `mount` disabled there (no
display server or udisks daemon), and the managed shell exports
`COLORTERM=truecolor` so delta diffs and lazygit keep their 24-bit theme colors
when SSH/tmux drop the variable.

## Rebuild

```bash
nr    # nh os switch $NIXCONF          (diff + nom output)
nrb   # nh os build $NIXCONF           (build without activating)
nrt   # nh os test $NIXCONF            (activate for testing only)
nro   # nh os boot $NIXCONF            (make the next boot use it)
dr    # nh darwin switch $NIXCONF
drb   # nh darwin build $NIXCONF
hm    # nh home switch $NIXCONF#<profile>
hmb   # nh home build $NIXCONF#<profile>
```

`drc` and `hmc` stay on `darwin-rebuild check` / `home-manager build --check`
because `nh` has no `check` subcommand.

Before switching, `nvd diff` (`nd`) shows exactly which packages and versions
change between the current and the next generation.

## Deploy to the server

The server is reachable over SSH (fail2ban + key-only auth). Build locally and
push the closure instead of building on the server:

```bash
dep      # deploy $NIXCONF#headless-worker
depr     # deploy --remote-build $NIXCONF#headless-worker
```

`deploy-rs` activates the profile and rolls back automatically if the new
system fails its activation check. It needs root SSH access and the server host
key in `~/.ssh/known_hosts` (first connection must be verified manually).

For a fresh machine, `nixos-anywhere` (installed on every profile) is the
supported path:

```bash
nixos-anywhere --flake .#headless-worker root@<ip>
```

## Rollback

Every switch keeps the previous generation. From the boot menu pick the last
working entry, or from a running system:

```bash
nh os rollback                       # switch back to the previous generation
sudo nixos-rebuild switch --rollback # raw fallback
nro                                  # make the current config the boot default
```

`boot.loader.systemd-boot.configurationLimit = 10` and the weekly `nix.gc`
keep `/boot` and the store from filling up. `nix.gc.options` defaults to
`--delete-older-than 30d`; the server overrides it explicitly.

The workstation has no YubiKey port: it decrypts sops secrets with the software
age key at `~/.config/sops/age/keys.txt`. Back that file up separately; losing
it means re-keying every secret with the YubiKey.

## Root Nix config (Ubuntu hosts)

`nh clean`, `nixos-rebuild`, `nixos-install` and `sudo nix ...` read
`/etc/nix/nix.conf`, not the home-manager-generated `~/.config/nix/nix.conf`.
On a multi-user install, enable flakes there once:

```bash
sudo sh -c '
  grep -q "^experimental-features" /etc/nix/nix.conf ||
    echo "experimental-features = nix-command flakes" >> /etc/nix/nix.conf
'
sudo systemctl restart nix-daemon
```

`scripts/install.sh` does this automatically for new machines. Without it,
`nh clean all` removes the old profiles and then fails at the final
`nix store gc` with `experimental Nix feature 'nix-command' is disabled`.

## Add a host

1. Create `modules/hosts/<name>.nix` (import-tree picks it up automatically).
2. Use `config.nixconf.mkHostCommon { hostName = "<name>"; stateVersion = "26.05"; }`
   and one tier: `config.nixconf.nixosFeatures.base|server|desktop`.
3. Add the disko module and set `disko.devices.disk.main.device` (or reuse
   `config.nixconf.mkBtrfsLayout`).
4. Add the host to `nixosConfigurations` (the tested host list in
   `scripts/test-all.sh` is derived from the flake, nothing to edit).
5. If the host needs a new flake input, declare it in the feature module and
   run `nix run .#write-flake`; never edit `flake.nix` by hand.
6. `nix flake check`, then install with the ISO or `nixos-anywhere`.

## Secrets

```bash
sec    # sops $NIXCONF/secrets/secrets.yaml   (host secrets)
secx   # sops <file>                          (same key, any sops file)
```

The two aliases use `modules.sops.interactiveAgeKeyFile`, which defaults to the
YubiKey identity when `useYubikey = true` (touch required, cached 15 s) and to
`modules.sops.ageKeyFile` otherwise. `modules.sops.ageKeyFile` stays the identity
used by unattended activation, so a host can boot with a software key and still
edit secrets with the YubiKey.

`secrets/secrets.yaml` is the default sops file for every host that does not
override `modules.sops.secretsFile`: the Nextcloud password and the restic
credentials live there, so `sops.secrets.<NAME> = { }` needs no `sopsFile`.

Git `user.name`/`user.email` and the GitHub credentials are **not** sops
secrets. `modules/dev/git.nix` switches identity by directory
(`~/repos/personal/`), and `gh` keeps its token in the OS keyring after a
one-time login:

```bash
gh auth login --hostname github.com --git-protocol https --web \
  --scopes "repo,read:org,gist,workflow"
```

Only the machine that runs the login can use that host; the repo, sops files and
Nix store contain no CLI token. Run `gh auth status` to verify.

`modules.users.homeUsers` lists every account that gets a home-manager profile.
Hosts with more than one interactive account list them here so every feature
module wires the same configuration for each.

After adding a recipient or editing from a machine other than the YubiKey host,
re-key with `sops updatekeys secrets/secrets.yaml`. The former split
`env.yaml` is merged by `scripts/migrate-secrets-single-file.sh` (idempotent,
`--dry-run` supported).
