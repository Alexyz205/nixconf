_:
let
  # Shared SSH client config. The default identity is the plain `id_ed25519`
  # key; feature modules append their own keys (e.g. the resident YubiKey) via
  # `modules.ssh.identityFiles`. `SecurityKeyProvider internal` is the OpenSSH
  # default for FIDO2/`-sk` keys and is inert when none are present.
  sshClient =
    {
      config,
      lib,
      ...
    }:
    {
      options.modules.ssh = {
        enable = lib.mkEnableOption "SSH client config";
        identityFiles = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Extra identity files appended after the default ~/.ssh/id_ed25519";
        };
        personalHosts = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Include personal workstation/NAS/Proxmox host aliases in the generated SSH client config.";
        };
      };
      config = lib.mkIf config.modules.ssh.enable {
        # Local agent for key handles. Agent forwarding is only meaningful
        # with an agent running; the FIDO2 resident keys stay on the YubiKey
        # and every signature still needs a touch (or the software key's
        # passphrase) on the client. sshAuthSock exports SSH_AUTH_SOCK and
        # preserves a forwarded socket on hosts reached over SSH.
        services.ssh-agent.enable = true;
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          # devpod keeps its Host *.devpod entries in its own writable file
          # (SSH_CONFIG_PATH) because this config is a read-only store symlink.
          includes = [
            "~/.config/devpod/ssh_config"
          ];
          # PiHole serves workstation.alexyz.org (added with the other static
          # LAN names); use the name so the config survives address changes.
          # Trusted hosts opt in to agent forwarding here: onward ssh/git from
          # them uses the local agent (touch on the YubiKey at this end).
          settings =
            lib.optionalAttrs config.modules.ssh.personalHosts {
              workstation = {
                HostName = "workstation.alexyz.org";
                ForwardAgent = "yes";
              };
              # Short aliases for the NAS (PiHole static records).
              nas = {
                HostName = "nas.alexyz.org";
                ForwardAgent = "yes";
              };
              backup-nas = {
                HostName = "nas.alexyz.org";
                ForwardAgent = "yes";
              };
              # Proxmox node (web UI on 8006, SSH on 22).
              proxmox = {
                HostName = "proxmox.alexyz.org";
                ForwardAgent = "yes";
              };
              pve = {
                HostName = "proxmox.alexyz.org";
                ForwardAgent = "yes";
              };
            }
            // {
              "*" = {
                IdentityFile = [ "~/.ssh/id_ed25519" ] ++ config.modules.ssh.identityFiles;
                IdentitiesOnly = "yes";
                SecurityKeyProvider = "internal";
                # Connection multiplexing: the first SSH to a host pays the
                # handshake (and the YubiKey touch); later tabs, `ws` reattaches and
                # scp/git over SSH reuse the master socket for 10 minutes.
                # `ssh -O exit <host>` clears a stale master.
                ControlMaster = "auto";
                ControlPath = "~/.ssh/cm/%C";
                ControlPersist = "10m";
                ServerAliveInterval = 30;
                ServerAliveCountMax = 3;
                # Explicit, conservative client defaults (nothing here overrides a
                # per-host block): no forwarding unless a trusted host opts in,
                # no compression on LAN/VPN, a bounded connect timeout, and
                # hashed host names on disk. AddKeysToAgent loads a key into the
                # local agent on first use so it can be forwarded.
                AddKeysToAgent = "yes";
                ForwardAgent = "no";
                ForwardX11 = "no";
                ForwardX11Trusted = "no";
                Compression = "no";
                HashKnownHosts = "yes";
                StrictHostKeyChecking = "ask";
                UpdateHostKeys = "yes";
                TCPKeepAlive = "yes";
                IPQoS = "lowdelay throughput";
                ConnectTimeout = 10;
                ConnectionAttempts = 1;
                LogLevel = "INFO";
              };
            };
        };
        home.file.".ssh/cm/.keep".text = "";
      };
    };
in
{
  nixconf.modules.nixos.ssh =
    {
      config,
      lib,
      ...
    }:
    {
      options.modules.ssh.enable = lib.mkEnableOption "SSH server (openssh + fail2ban)";
      config = lib.mkIf config.modules.ssh.enable {
        services.openssh = {
          enable = true;
          settings = {
            PasswordAuthentication = false;
            KbdInteractiveAuthentication = false;
            PermitRootLogin = "no";
          };
        };
        services.fail2ban.enable = true;
        networking.firewall.allowedTCPPorts = lib.mkDefault [ 22 ];
      };
    };

  nixconf.modules.homeManager.ssh = sshClient;
}
