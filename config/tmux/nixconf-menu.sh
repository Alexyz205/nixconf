#!/usr/bin/env bash
# tmux control panel for the nixconf repo.
# Invoked from within a display-popup; runs the action directly.
set -euo pipefail

LOG="${NIXCONF_MENU_LOG:-/tmp/nixconf-menu.log}"
log() { printf '[%s] %s\n' "$(date '+%T')" "$*" >>"$LOG"; }
log "== invoke args='${1:-}' cwd='$(pwd)' =="

NIXCONF="${NIXCONF:-$HOME/repos/personal/nixconf}"
# The Nix wrapper exports absolute store paths; the $NIXCONF fallbacks keep the
# script usable straight from a source checkout.
REPO_SWITCHER="${NIXCONF_MENU_REPO_SWITCHER:-$NIXCONF/config/tmux/repo-switcher.sh}"
SESSION_SWITCHER="${NIXCONF_MENU_SESSION_SWITCHER:-$NIXCONF/config/tmux/session-switcher.sh}"
SSH_SWITCHER="${NIXCONF_MENU_SSH_SWITCHER:-$NIXCONF/config/tmux/ssh-switcher.sh}"

require_script() {
  [ -r "$1" ] && return 0
  log "missing script: $1"
  tmux display-message "nixconf: missing script $1"
  exit 0
}

case "${1:-}" in
sessions)
  log "sessions"
  require_script "$SESSION_SWITCHER"
  exec bash "$SESSION_SWITCHER"
  ;;
new-session)
  log "new-session"
  read -rp 'Session name: ' n || exit 0
  [ -n "$n" ] || exit 0
  # Create detached (never attach a nested client inside the popup), then move
  # the current client to it, exactly like repo-switcher/session-switcher.
  log "new-session name=$n cwd=$(pwd)"
  tmux new-session -Ad -s "$n" -c "$(pwd)" 2>>"$LOG"
  log "new-session rc=$?"
  tmux switch-client -t "$n" 2>>"$LOG"
  log "switch-client rc=$?"
  ;;
repo-switch)
  log "repo-switch"
  require_script "$REPO_SWITCHER"
  exec bash "$REPO_SWITCHER"
  ;;
ssh)
  log "ssh"
  require_script "$SSH_SWITCHER"
  exec bash "$SSH_SWITCHER"
  ;;
lazygit)
  log "lazygit"
  exec lazygit
  ;;
yazi)
  log "yazi"
  exec yazi
  ;;
*)
  log "unknown arg: ${1:-none}"
  tmux display-message "unknown menu action: ${1:-none}"
  exit 0
  ;;
esac
