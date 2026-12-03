#!/usr/bin/env bash
# =========================================================
# install.sh — one installer for every nixconf target
#
# Commands:
#   container (default)  Bootstrap inside a container / devpod as alexis:
#                        install Nix (single-user, no systemd), use the
#                        mounted repo, activate the ultra-lean alexis@container
#                        profile. DevPod's dotfiles support runs this after
#                        setup (DOTFILES_URL/DOTFILES_SCRIPT context options).
#   server               Bootstrap a new server / image: install Nix
#                        (multi-user daemon), clone the repo, activate the
#                        server home-manager profile.
#
#   -s, --skip           Container mode: stop after dependency checks. DevPod
#                        passes it as NIXCONF_SKIP=1 (it cannot pass argv).
#
# Usage:  ./scripts/install.sh [command] [options]
# =========================================================
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname -- "$SCRIPT_DIR")"
readonly SCRIPT_DIR REPO_ROOT

# DevPod's dotfiles support clones this repo to $HOME/dotfiles and runs the
# script from there. Prefer the mounted workspace so home-manager points at the
# checkout the user is actually editing.
find_workspace_repo() {
  local candidate
  for candidate in /workspaces/*; do
    if [[ -f "$candidate/flake.nix" && -d "$candidate/.git" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

if [[ -n ${NIXCONF:-} ]]; then
  INSTALL_DIR="$NIXCONF"
elif [[ $REPO_ROOT == "$HOME/dotfiles" ]] && WORKSPACE_REPO="$(find_workspace_repo)"; then
  INSTALL_DIR="$WORKSPACE_REPO"
elif [[ -f "$REPO_ROOT/flake.nix" ]]; then
  # Running from a checkout (local clone or the devpod-mounted workspace).
  INSTALL_DIR="$REPO_ROOT"
else
  INSTALL_DIR="$HOME/repos/personal/nixconf"
fi
readonly INSTALL_DIR
readonly REPO_URL="https://github.com/Alexyz205/nixconf.git"

INSTALL_NIX=1
ASSUME_YES=0
SKIP=0
COMMAND="container"
HM_CONFIG=""

# DevPod runs the dotfiles script without argv (exec.Command in
# cmd/agent/workspace/install_dotfiles.go), so `devpod up
# --dotfiles-script-env NIXCONF_SKIP=1` is the only way to pass the switch.
case "${NIXCONF_SKIP:-}" in
1 | all | true | yes) SKIP=1 ;;
esac

usage() {
  cat <<EOF
Usage: install.sh [command] [options]

Commands:
  container (default)  Bootstrap inside a container / devpod as alexis:
                       single-user Nix, use the mounted repo, activate the
                       alexis@container profile (zsh, starship, tmux,
                       yazi, lazygit/lazyvim, devenv, opencode).
  server               Bootstrap a new server/image: multi-user Nix (daemon),
                       clone repo, activate the server home-manager profile.
  -h, --help           Show this help message

Options:
  -y, --yes            Assume yes to all prompts
  -n, --no-nix         Skip the Nix installer (Nix already present)
  -s, --skip           Container mode: stop after dependency checks (no Nix,
                       no home-manager, no shell change). Same as
                       NIXCONF_SKIP=1, which DevPod can pass with
                       devpod up . --dotfiles-script-env NIXCONF_SKIP=1.

Exit codes: 0=success 1=error 2=usage 3=dependencies
EOF
}

log() { printf '==> %s\n' "$*" >&2; }
warn() { printf '!!  %s\n' "$*" >&2; }
err() { printf '[ERROR] %s\n' "$*" >&2; }

confirm() {
  local prompt="$1"
  if [[ $ASSUME_YES == "1" ]]; then
    return 0
  fi
  # Non-interactive stdin (devpod / CI bootstrap): assume yes instead of
  # letting `read` fail on EOF and skipping the setup.
  if [[ ! -t 0 ]]; then
    return 0
  fi
  local reply
  printf '%s [y/N] ' "$prompt" >&2
  read -r reply
  case "$reply" in
  y | Y | yes | YES) return 0 ;;
  *) return 1 ;;
  esac
}

check_deps() {
  local missing=()
  for cmd in curl git; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
  done
  if [[ ${#missing[@]} -eq 0 ]]; then
    return 0
  fi

  if [[ $COMMAND == "container" ]] && command -v apt-get >/dev/null 2>&1; then
    log "Installing missing base deps with apt: ${missing[*]}"
    local sudo=""
    [[ "$(id -u)" == "0" ]] || sudo="sudo"
    $sudo apt-get update -qq
    $sudo apt-get install -y -qq "${missing[@]}" >/dev/null 2>&1 || {
      err "apt failed to install: ${missing[*]}"
      exit 3
    }
    return 0
  fi

  err "Missing dependencies: ${missing[*]}"
  err "Install them with your package manager, e.g. apt install git curl"
  exit 3
}

# -----------------------------------------------------------
# Nix bootstrap (shared by container + server)
# -----------------------------------------------------------

ensure_nix() {
  local mode="$1" # "single" (container) or "daemon" (server)
  if command -v nix >/dev/null 2>&1; then
    log "Nix already installed ($(nix --version))"
    return 0
  fi
  if [[ $INSTALL_NIX == "0" ]]; then
    err "Nix is required but not found; pass without --no-nix to install it."
    exit 3
  fi

  if ! confirm "Nix is not installed. Download and run the official installer?"; then
    err "Aborted — install Nix manually: https://nixos.org/download/"
    exit 1
  fi

  local tmp
  tmp="$(mktemp "${TMPDIR:-/tmp}/nix-install.XXXXXX.sh")"
  trap 'rm -f "${tmp:-}"' EXIT

  log "Downloading official Nix installer..."
  if ! curl -fsSL https://nixos.org/nix/install -o "$tmp"; then
    err "Failed to download the Nix installer."
    exit 1
  fi

  if [[ $mode == "single" ]]; then
    export USER="${USER:-$(id -un)}"
    export LOGNAME="${LOGNAME:-$USER}"
    # Running as root in a container: the installer wants `sudo` (absent) to
    # create /nix, and Nix hardcodes `build-users-group = nixbld` when run as
    # root (no such group in the image). Pre-create /nix and pin an empty
    # build-users-group so neither is needed — no extra packages required.
    if [[ "$(id -u)" == "0" ]]; then
      if [[ ! -d /nix ]]; then
        log "Pre-creating /nix (running as root, no sudo available)..."
        mkdir -m 0755 /nix
        chown root /nix
      fi
      if [[ ! -e /etc/nix/nix.conf ]]; then
        log "Disabling build-users-group in /etc/nix/nix.conf (no nixbld group)..."
        mkdir -p /etc/nix
        printf 'build-users-group =\n' >/etc/nix/nix.conf
      fi
    else
      # Single-user /nix must belong to the invoking user. The devcontainer
      # Feature intentionally leaves it unset so this runs after DevPod's UID
      # remap; the branch also keeps the script usable standalone.
      if [[ ! -d /nix ]]; then
        log "Pre-creating /nix owned by $USER..."
        if command -v sudo >/dev/null 2>&1; then
          sudo install -d -m 0755 -o "$(id -u)" -g "$(id -g)" /nix
        else
          err "/nix is missing and sudo is not available to create it."
          exit 3
        fi
      fi
      if [[ ! -w /nix ]]; then
        err "/nix exists but is not writable by $USER."
        err "Fix ownership (e.g. sudo chown -R $(id -u):$(id -g) /nix) or recreate the container."
        exit 3
      fi
    fi
    log "Running installer (single-user, no daemon — container mode)..."
    # Flakes are the only channel this repo needs; skip the installer's
    # nixpkgs channel add/update to keep devcontainer creation fast.
    if ! NIX_INSTALLER_NO_CHANNEL_ADD=1 sh "$tmp" --no-daemon; then
      err "Nix installer failed."
      exit 1
    fi
    # shellcheck disable=SC1091
    [[ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]] && . "$HOME/.nix-profile/etc/profile.d/nix.sh"
    # nix.sh no-ops unless USER is exported (not set in containers) — put the
    # profile bin on PATH explicitly so nix is usable in this same shell.
    export PATH="$HOME/.nix-profile/bin:$PATH"
    log "Nix installed (single-user). PATH is active in this shell."
  else
    log "Running installer (multi-user, daemon mode)..."
    # Run as the current user; sudo prompts appear if needed. NOT piped.
    if ! sh "$tmp" --daemon; then
      err "Nix installer failed."
      exit 1
    fi
    if [[ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
      # shellcheck disable=SC1091
      . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
    fi
    log "Nix installed. Note: you may need to start a new shell for PATH updates."
  fi
}

ensure_flakes() {
  # Home-manager writes ~/.config/nix/nix.conf, but root/sudo invocations
  # (nixos-rebuild, nixos-install, `nh clean`'s final `nix store gc`) read the
  # system config. Enable flakes there too, once.
  if [[ ! -e /etc/nix/nix.conf ]]; then
    return 0
  fi
  if grep -q '^experimental-features' /etc/nix/nix.conf; then
    return 0
  fi
  log "Enabling nix-command/flakes in /etc/nix/nix.conf (needed by sudo/nh clean)..."
  if [[ "$(id -u)" == 0 ]]; then
    printf 'experimental-features = nix-command flakes\n' >>/etc/nix/nix.conf
  else
    printf 'experimental-features = nix-command flakes\n' | sudo tee -a /etc/nix/nix.conf >/dev/null
  fi
}

clone_repo() {
  if [[ -d "$INSTALL_DIR/.git" ]]; then
    log "Repo already present at $INSTALL_DIR"
    return 0
  fi
  log "Cloning $REPO_URL -> $INSTALL_DIR"
  mkdir -p "$(dirname "$INSTALL_DIR")"
  git clone "$REPO_URL" "$INSTALL_DIR"
}

# Keep the profile's stable NIXCONF path pointing at the checkout in use. In
# devpod that is the mounted workspace, so home-manager never needs an impure
# env read and the flake outputs stay cacheable.
link_repo() {
  local link="$HOME/repos/personal/nixconf"
  if [[ $INSTALL_DIR == "$link" ]]; then
    return 0
  fi
  mkdir -p "$(dirname "$link")"
  if [[ -e $link && ! -L $link ]]; then
    warn "$link exists and is not a symlink; leaving it untouched."
    return 0
  fi
  ln -sfn "$INSTALL_DIR" "$link"
  log "Linked $link -> $INSTALL_DIR"
}

allow_devenv() {
  local devenv="$HOME/.nix-profile/bin/devenv"
  [[ -x $devenv && -f "$INSTALL_DIR/devenv.nix" ]] || return 0
  log "Trusting the devenv workspace..."
  (cd "$INSTALL_DIR" && "$devenv" allow >/dev/null 2>&1) ||
    warn "devenv allow failed; run it manually in $INSTALL_DIR."
}

activate_home() {
  local cfg="$HM_CONFIG"
  log "Activating standalone home-manager config '$cfg' (tools + dotfiles + aliases)..."
  if ! confirm "Activate home-manager config '$cfg' now?"; then
    warn "Skipped. Re-run with: nix run '$INSTALL_DIR#homeConfigurations.$cfg.activationPackage'"
    return 0
  fi
  # Containers often lack a USER/LOGNAME export (home-manager activation needs
  # them) and sit behind a TLS-intercepting proxy whose CA is in the system
  # bundle — point nix's git fetches at it so corporate CAs are honoured.
  export USER="${USER:-$(id -un)}"
  export LOGNAME="${LOGNAME:-$USER}"
  if [[ -e /etc/ssl/certs/ca-certificates.crt ]]; then
    export NIX_SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
    export NIX_GIT_SSL_CAINFO=/etc/ssl/certs/ca-certificates.crt
  fi
  # The devcontainer base image ships its own ~/.zshrc / ~/.zprofile (Oh My
  # Zsh). Standalone activation has no `home-manager.backupFileExtension`, so
  # back clobbered files up via the env var the activation script reads.
  export HOME_MANAGER_BACKUP_EXT="hm-backup"
  # shellcheck disable=SC2016
  (cd "$INSTALL_DIR" && nix --extra-experimental-features "nix-command flakes" run "$INSTALL_DIR#homeConfigurations.$cfg.activationPackage")
  log "Home-manager activated. Start a new shell to pick up zsh + aliases."
}

# devpod reads the user's shell from /etc/passwd, then execs it BY BASENAME
# resolved through PATH (its ssh server does `filepath.Base(passwdShell)` and
# `exec.Command("zsh")`). A nix-store path in passwd therefore never works —
# zsh must be reachable by name, so symlink it into /usr/local/bin.
set_login_shell() {
  local zsh="$HOME/.nix-profile/bin/zsh"
  [[ -x $zsh ]] || zsh="$(command -v zsh 2>/dev/null || true)"
  [[ -x $zsh ]] || {
    warn "zsh not found in the home-manager profile; keeping the default shell."
    return 0
  }
  # alexis gets passwordless sudo from the devcontainer user-sync Feature for
  # privileged bits (symlink, /etc/shells, chsh).
  local sudo=""
  [[ "$(id -u)" == "0" ]] || sudo="sudo"
  local zsh_path=/usr/local/bin/zsh
  if [[ ! -d /usr/local/bin ]]; then
    zsh_path=/usr/bin/zsh
  fi
  $sudo ln -sf "$zsh" "$zsh_path"
  local user
  user="$(id -un)"
  if command -v chsh >/dev/null 2>&1; then
    grep -qs "^${zsh_path}$" /etc/shells 2>/dev/null || $sudo sh -c "echo '$zsh_path' >> /etc/shells"
    if [[ "$(getent passwd "$user" 2>/dev/null | cut -d: -f7)" != "$zsh_path" ]]; then
      $sudo chsh -s "$zsh_path" "$user"
      log "Set login shell to zsh for $user ($zsh_path)."
    fi
  elif command -v usermod >/dev/null 2>&1; then
    $sudo usermod -s "$zsh_path" "$user"
    log "Set login shell to zsh for $user ($zsh_path)."
  else
    warn "No chsh/usermod available — run 'zsh' manually until you set the shell."
  fi
}

# -----------------------------------------------------------
# container mode (default) / server mode
# -----------------------------------------------------------

cmd_container() {
  check_deps
  if [[ $SKIP == "1" ]]; then
    log "Skipping container bootstrap (--skip / NIXCONF_SKIP): Nix, home-manager and the login shell are untouched."
    return 0
  fi
  if [[ "$(id -un)" != "alexis" ]]; then
    err "Container mode only supports the alexis dev user (running as $(id -un))."
    err "Use the repo devcontainer; its user-sync Feature creates alexis before DevPod runs the dotfiles script."
    exit 1
  fi
  HM_CONFIG="alexis@container"
  ensure_nix single
  ensure_flakes
  clone_repo
  link_repo
  activate_home
  allow_devenv
  set_login_shell

  cat <<EOF

Container bootstrap complete.

What was set up:
  - User:         alexis (DevPod remaps UID/GID to the host)
  - Nix:          single-user (no daemon — containers have no systemd)
  - Flakes:       enabled in $HOME/.config/nix/nix.conf
  - Repo:         $INSTALL_DIR
  - Home-manager: $HM_CONFIG (zsh + starship + tmux + yazi + lazygit/lazyvim +
                  devenv + opencode)
  - Login shell:  zsh (devpod now drops you straight into it)

Next steps:
  1. Re-run 'devpod up' (or 'devpod ssh') to start the container shell as zsh.
  2. Project-specific tooling (LSPs, languages, CI checks) comes from the
     repo's devenv.nix, not from the ultra-lean container profile.
EOF
}

cmd_server() {
  check_deps
  HM_CONFIG="alexis@server"
  ensure_nix daemon
  ensure_flakes
  clone_repo
  activate_home

  cat <<EOF

Server bootstrap complete.

What was set up:
  - Nix:          multi-user (daemon mode)
  - Flakes:       enabled in $HOME/.config/nix/nix.conf
  - Repo:         $INSTALL_DIR
  - Home-manager: $HM_CONFIG (tools: git, neovim/lazyvim, lazygit, gh, bat, eza,
                   zoxide, starship, tmux, yazi, btop, tv, devenv, opencode, ...)

Next steps:
  1. Restart your shell (or 'source ~/.zshrc') so the tools + aliases are active.
  2. Manage it later with 'home-manager switch --flake $INSTALL_DIR'.
EOF
}

# -----------------------------------------------------------
# arg parsing
# -----------------------------------------------------------

main() {
  # First positional arg selects the command; the rest are flags / dirs.
  if [[ $# -gt 0 ]] && [[ $1 == "container" || $1 == "server" ]]; then
    COMMAND="$1"
    shift
  fi

  while [[ $# -gt 0 ]]; do
    case "$1" in
    -y | --yes) ASSUME_YES=1 ;;
    -n | --no-nix) INSTALL_NIX=0 ;;
    -s | --skip) SKIP=1 ;;
    -h | --help)
      usage
      exit 0
      ;;
    -*)
      err "Unknown option: $1"
      usage >&2
      exit 2
      ;;
    esac
    shift
  done

  case "$COMMAND" in
  container) cmd_container ;;
  server) cmd_server ;;
  esac
}

main "$@"
