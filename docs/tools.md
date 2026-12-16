# Tool inventory and purpose

This is the long-form map of what nixconf installs, why it is there, and which
command to reach for. It covers the shell, the dev environment, the Nix
tooling, the quality gates and the system helpers. Application-only desktop
packages (Vesktop/Discord, browsers, Steam, ArtCraft, Blender/FreeCAD) are
listed at the end; their configuration lives in their own feature modules.

## How tools are delivered

| Source                     | Scope                                                                                                                          | Where                |
| -------------------------- | ------------------------------------------------------------------------------------------------------------------------------ | -------------------- |
| `modules/core/*`           | module registry and `base`/`server`/`desktop` tiers, options, checks, flake-file wiring                                        | flake + NixOS + HM   |
| `modules/shell/*`          | interactive shell, terminal, file navigation, fuzzy finding                                                                    | NixOS + home-manager |
| `modules/dev/packages.nix` | package groups (`basic`, `nixTools`, `ciSecurity`, `nixPackaging`, `security`, `devTools`, `desktop`)                          | NixOS + home-manager |
| `modules/dev/*`            | git, GitLab/`glab`, lazygit, lazydocker, LazyVim, OpenCode, devenv                                                             | NixOS + home-manager |
| `modules/platform/*`       | boot, disko, impermanence, nix, users, SSH, sops, security, YubiKey, network/tuning, monitoring, Secure Boot, Wake-on-LAN      | NixOS                |
| `modules/services/*`       | podman, containers/devpod, Ollama, Nextcloud, NAS, restic backup, Tailscale                                                    | NixOS                |
| `modules/apps/*`           | Chromium, Thunderbird, imv, YouTube Music (`pear-desktop`), Claude, Vesktop (Discord), Bitwarden, RDP (Remmina/FreeRDP)        | NixOS + home-manager |
| `modules/desktop/*`        | niri, Noctalia, lock screen, wallpaper, hidden-apps                                                                            | NixOS + home-manager |
| `modules/gaming/*`         | Steam, Heroic, Prism, controller, Moonlight, Moonshine                                                                         | NixOS + home-manager |
| `modules/creative/*`       | Blender, FreeCAD, ArtCraft suite                                                                                               | NixOS + home-manager |
| `modules/darwin/*`         | macOS system defaults, fonts, Homebrew, nix, security                                                                          | nix-darwin           |
| `modules/hosts/*`          | host entrypoints composed from the base/server/desktop tiers                                                                   | flake outputs        |
| `devenv.nix`               | this repo's `disko`/`shellcheck` prerequisites, `devenv/editor/common`, treefmt, git hooks and tasks                           | repo dev shell       |
| per-project `devenv.nix`   | compilers, Terraform CLI, kubectl, Helm, language runtimes and extra editor tooling                                            | each project         |
| flake inputs               | `wrapper-modules` (wrapped niri), `nix-index-database`, `disko`, `sops-nix`, `lanzaboote`, `stylix`, `home-manager`, `lazyvim` | flake                |

ArtCraft packages come from nixpkgs and follow `nix flake update`; the flake
outputs are named `photocraft`, `lightcraft`, etc. Blender also comes from
nixpkgs, wrapped for the system theme and XDG launcher.

The package groups are toggles, with a master `modules.packages.enable` switch
(default true):

```nix
modules.packages.ciSecurity = false;
modules.packages.nixPackaging = false;
```

`basic`, `nixTools`, `ciSecurity` and `nixPackaging` default to true.
`security`, `devTools` and `desktop` default to false and are switched on by the
host/profile tiers; the container profile starts from `basic` + `nixTools`.

## Shell and terminal

| Tool              | Command / alias                                                         | Purpose                                                                                                            |
| ----------------- | ----------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| Zsh               | `zsh`                                                                   | Interactive shell; vi keymap, autosuggestions, syntax highlighting, 100k shared history                            |
| Starship          | prompt                                                                  | Fast cross-shell prompt with git/nix/language segments                                                             |
| tmux              | `t`, `tmux`                                                             | Persistent sessions, panes, popups, smart window rename                                                            |
| `sshh` / `ws`     | `sshh <host> [session]`, `ws` (macOS)                                   | Attach/create a persistent remote tmux session; `ws` targets the workstation                                       |
| zoxide            | `z`, `zi`                                                               | Frecency directory jumping (`z nixconf`)                                                                           |
| fzf               | `fzf`                                                                   | Fuzzy finder for files, shell history and LazyVim                                                                  |
| eza               | `ls`, `ll`, `la`, `lt`, `lta`, `ltl`, `ldir`, `lm`, `lz`, `ldu`, `ldus` | `ls` replacement with git status, icons, tree                                                                      |
| bat               | `bat`                                                                   | Syntax highlighter; pager for files, `git diff`, `gh`/`glab` (plain style, no grid)                                |
| yazi              | `y`, `ygr`                                                              | Terminal file manager with previews, mounts, bulk rename; `ygr` opens the git root                                 |
| television (`tv`) | `tv`, `f`, `Ctrl+T`, `Ctrl+R`, `tv clipboard`                           | Fuzzy picker for files, history, channels and clipboard history; `f` opens it, the keys drive autocomplete/history |
| Ghostty           | `ghostty`                                                               | GPU terminal; tmux integration and config                                                                          |
| btop              | `btop`                                                                  | Process/CPU/GPU/network dashboard (CUDA support on the workstation)                                                |
| dust              | `dst`, `dsz`                                                            | Visual disk-usage tree (`du` replacement)                                                                          |
| duf               | `duf`                                                                   | Readable filesystem/free-space overview (`df` replacement)                                                         |
| delta             | `delta`                                                                 | Side-by-side syntax-highlighted git diffs                                                                          |
| lazygit           | `lg`                                                                    | TUI for staging, commits, branches, rebase, worktrees                                                              |
| cliphist          | `cliphist`                                                              | Wayland clipboard history; backs the `tv clipboard` channel (workstation and nixconf-work)                         |
| imv               | `imv`                                                                   | Lightweight image viewer (Wayland/X11)                                                                             |
| Moonlight         | `moonlight-qt`                                                          | Low-latency Sunshine client; RDP/Remmina stays as the console fallback                                             |

## Core CLI

| Tool             | Purpose                                                              |
| ---------------- | -------------------------------------------------------------------- |
| `curl`, `wget`   | HTTP clients; installer downloads use temp files, never `curl \| sh` |
| `openssl`        | TLS/cert inspection and key tooling                                  |
| `ripgrep` (`rg`) | Fast recursive content search; preferred over `grep`                 |
| `fd`             | Fast file-name search; preferred over `find`                         |
| `jq`             | JSON querying/filtering                                              |
| `yq`             | YAML/JSON/XML/TOML querying and conversion                           |
| `tree-sitter`    | Parser CLI, grammar tests and syntax tooling                         |
| `fastfetch`      | Fast system information summary                                      |
| `wakeonlan`      | `wol <MAC>`, `wsw`: send a Wake-on-LAN magic packet                  |
| `tokei`          | Code statistics by language (files, code, comments, blanks)          |
| `sd`             | Simpler, faster `sed` for find/replace with literal/regex            |
| `7z`, `tar`      | 7z (`p7zip`) for 7z/zip/rar; `tar` from the base system              |

## Nix ecosystem

| Tool                         | Purpose                                                                            | Alias                                                             |
| ---------------------------- | ---------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| `nh`                         | Rebuild CLI for NixOS/Darwin/HM: build tree, package diff, `nom`, clean, search    | `nr`/`nrb`/`nrt`/`nro`, `dr`/`drb`/`drc`, `hm`/`hmb`/`hmc`, `nhc` |
| `nvd`                        | Diff two NixOS/HM generations: packages, versions, sizes                           | `nd`                                                              |
| `nix-output-monitor` (`nom`) | Turns Nix build logs into a live dependency/build tree                             | `nb`                                                              |
| `nix-tree`                   | Interactive closure browser: sizes, dependencies, why a path exists                | —                                                                 |
| `nix-index-database`         | Weekly nixpkgs index; powers `nix-locate`, `command-not-found` and wrapped `comma` | `, tool`                                                          |
| `nixos-anywhere`             | Install NixOS over SSH (partition, kexec, install)                                 | —                                                                 |
| `deploy-rs`                  | Push a built closure to a remote host with activation check and rollback           | `dep`, `depr`                                                     |
| `nix-init`                   | Scaffold a new package derivation with hash prefetching and license detection      | —                                                                 |
| `nurl`                       | Generate `fetchurl`/`fetchFromGitHub` calls and hashes from a URL                  | —                                                                 |
| `nixpkgs-review`             | Build/test a nixpkgs PR locally and report failures                                | —                                                                 |
| `disko`                      | Declarative partitioning/formatting used by the installer                          | —                                                                 |
| `sops-nix`                   | Decrypt secrets at activation (see Secrets)                                        | —                                                                 |

Notes:

- `nh` handles sudo/elevation and shows a diff before activation. On profiles
  whose username contains a dot `hm`/`hmb` use nh's auto-detection
  (`nh home switch $NIXCONF`) because nh treats dotted explicit keys as
  attribute paths.
- `nr`/`nrb`/`nrt`/`nro` mirror `nixos-rebuild switch/build/test/boot`;
  `dr`/`drb` are `nh darwin`, `drc` is `darwin-rebuild check`; `hm`/`hmb` are
  `nh home`, `hmc` is `home-manager build --check`.
- `nb` is `nom build`, `nd` is `nvd diff`, `nhc` is `nh clean all --keep-since 7d`.
- `nc` is `nix flake check`, `nu` is `nix flake update`, `nl` is
  `nix flake lock`, `ngc` is `nix store gc`, `ngo` is `nix store optimise`.
- `nix-index-database` replaces the old `programs.command-not-found` database;
  `nix-locate` and `,` use the same weekly index.

## CI, security and supply chain

| Tool         | Purpose                                                                               | Where used                     |
| ------------ | ------------------------------------------------------------------------------------- | ------------------------------ |
| `actionlint` | Lint GitHub Actions workflows (expressions, shellcheck on `run:` blocks, permissions) | pre-commit hook, `checks.lint` |
| `yamllint`   | YAML syntax/style checks                                                              | pre-commit hook, `checks.lint` |
| `gitleaks`   | Secret scanning of the staged diff (hook) and working tree (task/check)               | pre-commit hook, `checks.lint` |
| `trivy`      | Misconfiguration and secret scanning; also vulnerabilities/images/IaC                 | pre-push hook, `repo:security` |

Configuration:

- `.yamllint.yml` is `extends: relaxed` with `line-length` disabled.
- `.gitleaks.toml` allowlists the FIDO2 resident-key handle at
  `config/ssh/id_ed25519_sk_rk_alexis-perso` (the private key never leaves the
  YubiKey) and the same filename string in `modules/platform/yubikey.nix`.
- `repo:security` skips that one file; see the note at the end.

Commands:

```bash
actionlint
yamllint -c .yamllint.yml .github/workflows
gitleaks dir . --no-banner --redact --config .gitleaks.toml
trivy fs --scanners misconfig,secret --severity HIGH,CRITICAL .
```

## LSPs, formatters and linters

nixconf no longer installs a global language-tooling set. Each repository's
`devenv.nix` provides the binaries through `devenv/editor/*`; the only global
exceptions are the CI tools (`actionlint`, `yamllint`, `gitleaks`, `trivy`)
from the `ciSecurity` group. LazyVim's
`config/lazyvim/plugins/lsp.lua` and `langs.lua` enable only the servers,
formatters and linters whose executable is on `PATH`.

| Language  | LSP                                                             | Formatter       | Linter                                  | devenv module               |
| --------- | --------------------------------------------------------------- | --------------- | --------------------------------------- | --------------------------- |
| Nix       | `nixd`                                                          | `nixfmt`        | `statix`, `deadnix`                     | `nix`                       |
| Shell     | `bash-language-server`                                          | `shfmt`         | `shellcheck`                            | `shell`                     |
| Python    | `basedpyright`                                                  | `ruff`          | `ruff`                                  | `python` (+ `debugpy`)      |
| Lua       | `lua-language-server`                                           | `stylua`        | `luacheck`                              | `lua`                       |
| Markdown  | `marksman`                                                      | `prettierd`     | `markdownlint-cli2`                     | `markdown`                  |
| YAML      | `yaml-language-server`                                          | `prettierd`     | `yamllint`, `actionlint` (GH workflows) | `yaml`                      |
| JSON      | `vscode-langservers-extracted`                                  | `prettierd`     | —                                       | `json`                      |
| TOML      | `taplo`                                                         | `taplo`         | —                                       | `toml`                      |
| Terraform | `terraform-ls`                                                  | `terraform fmt` | `tflint`                                | `terraform`                 |
| C/C++     | `clangd` (`clang-tools`)                                        | `clang-format`  | `clang-tidy` (not wired in LazyVim)     | `cpp` (+ `gdb`, `codelldb`) |
| CMake     | `neocmakelsp`                                                   | `gersemi`       | `gersemi --check`                       | `cmake`                     |
| Docker    | `dockerfile-language-server`, `docker-compose-language-service` | —               | `hadolint` (currently omitted)          | `docker`                    |
| Ansible   | `ansible-language-server`                                       | —               | `ansible-lint`                          | `ansible`                   |
| Helm      | `helm-ls`                                                       | —               | `helm lint` (project CLI)               | `helm`                      |

`devenv/editor/common` is the usual base; `devenv/editor/all` imports every
language module. This repo's `devenv.nix` adds the `disko`/`shellcheck` test
prerequisites and imports `devenv/editor/common/devenv.nix`; the commented
template for other repos is `examples/devenv.nix`. Terraform and Helm CLIs stay
project-specific (Terraform is unfree).

## Secrets and identity

| Tool                            | Purpose                                                                              |
| ------------------------------- | ------------------------------------------------------------------------------------ |
| `sops`                          | Edit/decrypt encrypted YAML (`secrets/secrets.yaml`)                                 |
| `age`                           | Modern encryption used by sops; YubiKey plugin for hardware identity                 |
| `age-plugin-yubikey`            | Age identity backed by the YubiKey                                                   |
| `gnupg`                         | GPG keys/signing where needed                                                        |
| `restic` / `restic-nas`         | Encrypted deduplicated backups; `restic-nas` sets the repo and password (`rs` alias) |
| `ssh`, `ssh-keygen`             | SSH keys, resident FIDO2 keys, initrd/remote access                                  |
| `pamu2fcfg`, `pam_u2f`, `ykman` | FIDO2 enrollment, sudo/login/U2F mapping, YubiKey management                         |
| `bitwarden` (`bw` + desktop)    | Password manager / CLI                                                               |
| `gh`, `glab`                    | GitHub/GitLab CLIs; credentials come from interactive login, not sops                |

Rules: never print or commit plaintext secrets; `sec` edits
`secrets/secrets.yaml`; decryption needs the YubiKey except on the workstation
(software age key). `gh auth login` and `glab auth login` store their tokens in
the OS keyring (or their own 0600 config when no keyring runs); the repo only
wires the non-secret credential helpers. Git identity follows the directory
tree: `~/repos/personal/` is personal.

## Containers, infrastructure and AI

| Tool                                           | Purpose                                                                                                |
| ---------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| `podman`                                       | Rootless container runtime, docker-compatible socket                                                   |
| `docker` (`d`), `docker-compose` (`dc`), `dru` | Podman's docker/docker-compose wrappers; `dru` starts a throwaway Ubuntu shell with `$NIXCONF` mounted |
| `lazydocker` (`ld`)                            | TUI for containers, logs, stats, pruning                                                               |
| `devpod` (`ds`, `du`, `dun`)                   | Devcontainer workspaces over SSH (`dun` skips the bootstrap)                                           |
| `devenv`                                       | Per-repo declarative dev environments; auto-activates on `cd`                                          |
| `fabric` (`fabric-ai`)                         | AI prompt CLI; each pattern becomes an alias and `yt <url>` fetches YouTube transcripts                |
| `opencode`                                     | AI coding agent; config in `config/opencode`, MCP servers                                              |
| `nvim` (LazyVim)                               | Editor with the PATH-provided LSP/formatter set, yazi.nvim, opencode.nvim                              |

Rootless podman gets `overlay.ignore_chown_errors = "true"` through
`virtualisation.containers.storage.rootless.settings` (drop-in
`/etc/containers/storage.conf.d/10-nixos-rootless.conf`). Layers carrying
UIDs/GIDs that no subuid range can map then unpack with those IDs squashed to
the calling user instead of failing the pull with "potentially insufficient
UIDs or GIDs". Rootful is untouched.

## System operations

| Feature        | Tools                                                                         | Purpose                                                                      |
| -------------- | ----------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| Monitoring     | `node_exporter`, `smartd`, btrfs scrub, journald limits                       | Metrics on `127.0.0.1:9100`, disk health, silent-corruption detection        |
| Backup         | `restic` service, `restic-nas`                                                | Daily encrypted/pruned snapshots; enabled on workstation and headless-worker |
| Secure Boot    | `lanzaboote`, `sbctl`                                                         | Signed UKIs; opt-in per host (headless-worker auto-generates/enrolls keys)   |
| Wake-on-LAN    | `ethtool`, `wakeonlan`                                                        | Magic-packet wake (`wol`, `wsw`); hibernate/TPM2 opt-in                      |
| Remote desktop | `moonlight-qt`, `remmina`, `freerdp`                                          | Sunshine/Moonlight for low latency; RDP console fallback                     |
| Networking     | NetworkManager (desktops) or systemd-networkd (server), `nmcli`, `resolvectl` | Wired/Wi-Fi, DNS, firewall                                                   |
| Network tuning | BBR + `fq`, enlarged socket buffers, EEE disable                              | Low-latency/high-throughput links; opt-in per host                           |
| Disks          | `disko`, `lsblk`, `udisksctl`, `mount`                                        | Declarative layout and inspection                                            |
| Remote deploy  | `deploy-rs`, `nixos-anywhere`                                                 | Push closures; install over SSH                                              |

## Repo quality gates

Pre-commit (fast, staged):

- formatters: `nixfmt`, `shfmt`, `stylua`, `ruff format`, `prettierd` (Markdown)
- linters: `statix`, `deadnix`, `shellcheck`, `luacheck`, `actionlint`,
  `yamllint`, `markdownlint-cli2`, `ruff check`, `gitleaks`

Pre-push:

- `trivy` (misconfig + secrets)
- fast suite (`nix flake check`, dry-run eval, shellcheck)
- slow suite (`disko`, `iso`, `vm`)

Flake checks:

- `checks.format` — nixfmt/shfmt/shellcheck/statix/deadnix
- `checks.lint` — actionlint/yamllint/gitleaks
- `checks.tier-names` — every feature named by a tier is exported
- `checks.server-boot` — QEMU boot test (sshd, fail2ban, nix)

LazyVim uses the same set:

- conform: `clang-format` (C/C++), `gersemi` (CMake), `shfmt`, `nixfmt`,
  `stylua`, `ruff_format`, `terraform_fmt`, `prettierd` (JSON/YAML/Markdown),
  `taplo`
- nvim-lint: `statix` + `deadnix`, `shellcheck`, `yamllint`, `actionlint`
  (workflow filetype), `ansible_lint`, `luacheck`, `markdownlint-cli2`,
  `ruff`, `hadolint`, `tflint`, `terraform_validate`, `gersemi`
  (`hadolint` is configured but absent from `devenv/editor/docker`, so the
  PATH filter skips it)
- `<leader>xg` runs `gitleaks`, `<leader>xt` runs `trivy` in a terminal split
- `<leader>yc` opens `tv clipboard` when both `tv` and `cliphist` are on `PATH`

Shared configuration: `.yamllint.yml`, `.markdownlint-cli2.yaml`,
`.gitleaks.toml` and `ruff.toml` are used by both the hooks and LazyVim.

Tasks:

```bash
devenv tasks run repo:fmt
devenv tasks run repo:lint
devenv tasks run repo:secrets
devenv tasks run repo:security
devenv tasks run repo:stats
devenv tasks run test:all
```

## Which tool when

| Need                      | Use                                                             |
| ------------------------- | --------------------------------------------------------------- |
| Find text                 | `rg`; add `-t nix` for file types                               |
| Find files                | `fd`; `fzf`/`tv` interactively                                  |
| Navigate                  | `z` (frecency), `y` (file manager), `tv`                        |
| Clipboard history         | `tv clipboard`, `<leader>yc` in Neovim, `cliphist list`         |
| Git                       | `g`/`gs`/`gc`/`gp`/`gl`, `lg` for TUI, `delta` for diffs        |
| GitLab                    | `glab`, `gm`/`gml`/`gmv`/`gmc`/`gma`/`gmm`, `gci`/`gcil`/`gciv` |
| Remote shell              | `sshh <host>` (persistent tmux), `ws` on macOS                  |
| Containers                | `podman`, `d`/`dc`, `ld`                                        |
| AI                        | `opencode`, `fabric` pattern aliases, `yt <url>`                |
| Nix rebuild               | `nr` (switch), `nrb` (build), `nrt` (test), `nro` (boot)        |
| See what a switch changes | `nd`/`nvd diff`, `nh` output                                    |
| Debug a closure           | `nix-tree`                                                      |
| Run a missing tool        | `, tool`                                                        |
| Find a package            | `nix-locate`, `nh search`, `nix search`                         |
| Packaging                 | `nix-init`, `nurl`, `nixpkgs-review`                            |
| Code stats                | `tokei`                                                         |
| Secret scan               | `gitleaks`, `trivy fs --scanners secret`                        |
| Workflow lint             | `actionlint`                                                    |
| YAML lint                 | `yamllint`                                                      |
| Infra/image scan          | `trivy`                                                         |
| Remote install/deploy     | `nixos-anywhere`, `dep`/`depr`                                  |

## Security note

The repository tracks only public key material (`config/ssh/*.pub`). The
OpenSSH FIDO2 **resident-key handle** (`config/ssh/id_ed25519_sk_rk_alexis-perso`,
without the `.pub` suffix) is gitignored and provisioned per machine; the
private key never leaves the YubiKey. Gitleaks and Trivy would classify that
handle as a private key, so `.gitleaks.toml` allowlists the filename string
referenced from `yubikey.nix` and `repo:security` skips it with `--skip-files`.
The allowlist is deliberate even though the handle is not committed.

## Desktop applications (not dev tools)

The apps, gaming and creative modules install Chromium, Claude, Vesktop
(Discord), Steam/Heroic, Prism, Moonlight (client) and Moonshine (host),
Thunderbird, YouTube Music (`pear-desktop`), Bitwarden, Remmina/FreeRDP, imv,
ArtCraft (Photo/Light/PDF/Film/Word/Grid/Cad/Deck/SoundCraft), Blender and
FreeCAD (stock, no add-ons). They are enabled by the `desktop` tier and the
`personalExtra` profiles; see their modules for details. `vlc` is Linux-only;
macOS gets a smaller subset.
