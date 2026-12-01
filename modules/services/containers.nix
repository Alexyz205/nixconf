_:
let
  containerAliases = {
    d = "docker";
    dc = "docker-compose";
    ld = "lazydocker";
    dru = "docker run -it --rm -v $NIXCONF:/root/nixconf ubuntu bash";
    ds = "devpod ssh";
    du = "devpod up .";
    # No dotfiles bootstrap: DevPod execs the script without argv, so the
    # switch travels as an env var (install.sh reads NIXCONF_SKIP).
    dun = "devpod up . --dotfiles-script-env NIXCONF_SKIP=1";
  };
  dotfilesUrl = "https://github.com/Alexyz205/nixconf.git";
  # devpod runs the script with `exec.Command`, so args would be re-parsed as
  # its own CLI flags — keep this a bare path. Non-interactive bootstraps
  # auto-answer the prompts (see install.sh `confirm`).
  dotfilesScript = "scripts/install.sh";
  # Point DevPod at the real podman binary, not the podman-docker shim. The shim
  # reports itself as "docker", so DevPod skips its rootless-Podman handling and
  # `--userns keep-id`; that remaps alexyz to a host subuid and chowns the local
  # checkout. On non-Linux, keep the default docker binary.
  devpodRuntime =
    pkgs: if pkgs.stdenv.hostPlatform.isLinux then "${pkgs.podman}/bin/podman" else "docker";
  # Idempotent devpod setup script - re-applying the same values is a no-op,
  # but keeps stale context options (e.g. an old DOTFILES_SCRIPT) in sync.
  # Uses the store path directly: home-manager activation runs with a minimal
  # PATH (no ~/.nix-profile/bin), so `command -v devpod` would silently skip.
  devpodEnsure = pkgs: ''
    ensure_devpod() {
      local devpod="${pkgs.devpod}/bin/devpod"
      [ -x "$devpod" ] || return 0
      "$devpod" context set-options \
        -o DOTFILES_URL='${dotfilesUrl}' \
        -o DOTFILES_SCRIPT='${dotfilesScript}' \
        -o EXIT_AFTER_TIMEOUT='false' \
        -o SSH_CONFIG_PATH='~/.config/devpod/ssh_config' >/dev/null 2>&1 || true
      if ! "$devpod" provider list 2>/dev/null | grep -q docker; then
        "$devpod" provider add docker >/dev/null 2>&1 || true
      fi
      "$devpod" provider use docker >/dev/null 2>&1 || true
      "$devpod" provider set-options docker \
        -o DOCKER_PATH='${devpodRuntime pkgs}' >/dev/null 2>&1 || true
      # SSH by default: `devpod up` starts the workspace + configures ssh, but
      # never auto-opens a browser IDE (openvscode). Connect with `devpod ssh`.
      "$devpod" ide use none >/dev/null 2>&1 || true
    }
    ensure_devpod
  '';
  # Home-manager side shared by NixOS hosts and standalone profiles.
  homeConfig =
    {
      pkgs,
      ...
    }:
    {
      home.packages = with pkgs; [
        devpod
        docker-compose
      ];
      programs.zsh.shellAliases = containerAliases;
      home.activation.setupDevpod = devpodEnsure pkgs;
    };
in
{
  nixconf.modules.nixos.containers =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.containers.enable = lib.mkEnableOption "Container tooling (devpod, docker-compose)";
      config = lib.mkIf config.modules.containers.enable {
        # unqualified-search-registries so short image names (ubuntu:24.04)
        # resolve when devpod pulls via the podman docker provider.
        virtualisation.containers.registries.settings.unqualified-search-registries = [ "docker.io" ];
        environment.systemPackages = with pkgs; [
          devpod
          docker-compose
        ];
        home-manager.users = lib.genAttrs config.modules.users.homeUsers (_: homeConfig { inherit pkgs; });
      };
    };

  nixconf.modules.homeManager.containers =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.containers.enable = lib.mkEnableOption "Container tooling (devpod, docker-compose)";
      config = lib.mkIf config.modules.containers.enable (homeConfig {
        inherit pkgs;
      });
    };
}
