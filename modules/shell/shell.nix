_:
let
  palette = import ../../config/theme;
  lan = import ../../config/network/lan.nix;
  # nh resolves nixosConfigurations.<hostname> from the system hostname
  # verbatim; hosts with an uppercase hostname have lowercase flake attributes,
  # so the rebuild aliases pass the lowercase name explicitly.
  nhHost = "$(hostname | tr \"[:upper:]\" \"[:lower:]\")";
  baseAliases = {
    nf = "cd $NIXCONF";
    repos = "cd $REPOS";
    ".." = "cd ..";
    "..." = "cd ../..";
    "...." = "cd ../../..";
    mkdir = "mkdir -pv";
    p = "python";
    e = "exit";
    c = "clear";
    wol = "wakeonlan";
  };
  # Wake-on-LAN target: the magic packet is an L2 broadcast, so this only works
  # from a machine on the same LAN (the MacBook on the home network, or an
  # always-on host that is woken/ssh'd first).
  lanAliases = {
    wsw = "wakeonlan ${lan.workstation.mac}";
  };
  nixAliases = {
    nc = "nix flake check $NIXCONF";
    ngc = "nix store gc";
    ngo = "nix store optimise";
    nu = "nix flake update $NIXCONF";
    nl = "nix flake lock $NIXCONF";
    nb = "nom build";
    nd = "nvd diff";
    nhc = "nh clean all --keep-since 7d";
    dep = "deploy $NIXCONF#headless-worker";
    depr = "deploy --remote-build $NIXCONF#headless-worker";
  };
  nixosAliases = {
    # Rebuilds all go through nh. `nr`/`nrb`/`nrt`/`nro` mirror
    # nixos-rebuild switch/build/test/boot, with nh's diff + nom output.
    # nh auto-selects nixosConfigurations.<hostname> literally; hosts with an
    # uppercase hostname have lowercase flake attrs, so always pass the
    # lowercased hostname explicitly.
    nr = "nh os switch $NIXCONF -H ${nhHost}";
    nrb = "nh os build $NIXCONF -H ${nhHost}";
    nrt = "nh os test $NIXCONF -H ${nhHost}";
    nro = "nh os boot $NIXCONF -H ${nhHost}";
  };
  darwinAliases = {
    dr = "nh darwin switch $NIXCONF";
    drb = "nh darwin build $NIXCONF";
    # No nh equivalent for `darwin-rebuild check`.
    drc = "sudo darwin-rebuild check --flake $NIXCONF";
  };
  # macOS never runs a local tmux (TMUX_AUTO_START=0): `ws [session]` attaches
  # to the persistent tmux session on the workstation via the sshh helper.
  darwinRemoteAliases = {
    ws = "sshh workstation";
  };
  # The hm aliases must target the profile the shell actually runs in. Each
  # standalone profile sets modules.shell.hmProfile to its own flake key
  # (username@profile); only then are the aliases defined (a null hmProfile, as
  # on nix-darwin, means no hm alias).
  #
  # nh parses dots in an explicit config key as an attribute path, so profiles
  # whose username contains a dot use nh's auto-detection instead: with no
  # `#key`, nh resolves `$USER@$HOSTNAME`.
  hmAliases =
    profile:
    let
      explicit = builtins.match ".*\\..*" profile == null;
    in
    {
      hm = if explicit then "nh home switch $NIXCONF#${profile}" else "nh home switch $NIXCONF";
      hmb = if explicit then "nh home build $NIXCONF#${profile}" else "nh home build $NIXCONF";
      # nh has no `check` subcommand.
      hmc = "home-manager build --flake $NIXCONF#${profile} --check";
    };
  sharedFunctions = builtins.readFile ../../config/shell/functions.sh;
  zshExtra = builtins.readFile ../../config/shell/zsh-extra.zsh;

  mkShellCfg =
    extraAliases:
    {
      pkgs,
      config,
      lib,
      ...
    }:
    let
      # eza's theme.yml uses upper-case hex; the palette stores lower-case.
      c = lib.toUpper;
      nixconf = config.modules.shell.nixconfPath or "${config.home.homeDirectory}/repos/personal/nixconf";
      environmentVariables = {
        SHELL = "${pkgs.zsh}/bin/zsh";
        VISUAL = "nvim";
        EDITOR = "nvim";
        REPOS = "$HOME/repos";
        GITUSER = "alexyz205";
        GHREPOS = "$HOME/repos/github.com/alexyz205";
        NIXCONF = nixconf;
        EZA_CONFIG_DIR = "$XDG_CONFIG_HOME/eza";
        # One tmux per chain: macOS terminals are the local multiplexer
        # (Ghostty tabs/splits) and tmux only runs on the remote host, so the
        # MacBook never nests a local session under the workstation one.
        TMUX_AUTO_START = if pkgs.stdenv.hostPlatform.isDarwin then "0" else "1";
        BAT_THEME = "${palette.name}";
        # bat's default style is `full` (header + grid + numbers), which adds a
        # "STDIN" box every time bat pages another tool's output. Only style
        # plain when bat is acting as a pager; `bat file` keeps decorations.
        PAGER = "bat --style=plain";
        GIT_PAGER = "bat --style=plain";
        GH_PAGER = "bat --style=plain";
        GLAB_PAGER = "bat --style=plain";
        # bat falls back to PAGER for its own paging, so PAGER=bat would
        # re-exec bat recursively. Hand paging to less (bat adds -RFK itself).
        BAT_PAGER = "less";
        LANG = "en_US.UTF-8";
        # SSH/devpod and tmux do not forward COLORTERM from the outer terminal.
        # Without it delta falls back to 256-color (mangling the theme's hex
        # diff backgrounds) and lazygit's tcell UI drops to the 256-color
        # palette. Export it explicitly so every managed shell stays truecolor.
        COLORTERM = "truecolor";
      };
    in
    {
      programs.home-manager.enable = true;
      xdg.enable = true;
      # Manage ~/.config/mimeapps.list so feature modules can set default
      # applications (browser => chromium, images => imv, ...) declaratively.
      # Linux-only: the xdg.mimeApps module asserts non-darwin platforms.
      xdg.mimeApps.enable = pkgs.stdenv.hostPlatform.isLinux;
      # The desktop rewrites mimeapps.list as a regular file at login, so the
      # .backup from a previous switch is still there and the collision check
      # aborts activation. force skips that check and relinks the managed file.
      xdg.configFile = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        "mimeapps.list".force = true;
      };
      home = {
        # Standalone profiles have no `home-manager.backupFileExtension`; this
        # user-level option makes activation move clobbered files (e.g. a
        # desktop-created ~/.config/mimeapps.list) aside instead of failing.
        backupFileExtension = "backup";
        sessionPath = [
          # The home-manager profile bin (the generation ~/.nix-profile points
          # at): ensures every managed shell finds the tools without depending
          # on nix.sh (which no-ops when USER isn't exported, e.g. devpod exec).
          "${config.home.profileDirectory}/bin"
          "${config.home.homeDirectory}/bin"
          "${config.home.homeDirectory}/.local/bin"
        ];
      };
      home.sessionVariables = environmentVariables;
      home.file = {
        ".config/opencode/cli.json".source =
          config.lib.file.mkOutOfStoreSymlink "${nixconf}/config/opencode/cli.json";
        ".config/opencode/AGENTS.md".source =
          config.lib.file.mkOutOfStoreSymlink "${nixconf}/config/opencode/AGENTS.md";
        ".config/opencode/agents".source =
          config.lib.file.mkOutOfStoreSymlink "${nixconf}/config/opencode/agents";
        ".config/opencode/skills".source =
          config.lib.file.mkOutOfStoreSymlink "${nixconf}/config/opencode/skills";
        ".config/opencode/themes".source =
          config.lib.file.mkOutOfStoreSymlink "${nixconf}/config/opencode/themes";
        ".config/delta/${palette.slug}.gitconfig".text = ''
          # Generated from config/theme/default.nix — do not edit by hand.
          [delta "${palette.slug}"]
            # Always emit 24-bit codes; COLORTERM is not forwarded over SSH,
            # devpod or tmux, and delta's "auto" would then downgrade the hex
            # theme to approximated 256-color values.
            true-color = always
            blame-palette = "${palette.base} ${palette.mantle} ${palette.crust} ${palette.surface0} ${palette.surface1}"
            commit-decoration-style = "${palette.overlay0} bold box ul"
            dark = true
            file-decoration-style = "${palette.overlay0}"
            file-style = "${palette.text}"
            hunk-header-decoration-style = "${palette.overlay0} box ul"
            hunk-header-file-style = bold
            hunk-header-line-number-style = bold "${palette.subtext0}"
            hunk-header-style = file line-number syntax
            line-numbers-left-style = "${palette.overlay0}"
            line-numbers-minus-style = bold "${palette.red}"
            line-numbers-plus-style = bold "${palette.green}"
            line-numbers-right-style = "${palette.overlay0}"
            line-numbers-zero-style = "${palette.overlay0}"
            minus-emph-style = bold syntax "#54263c"
            minus-style = syntax "#3a1c2c"
            plus-emph-style = bold syntax "#215242"
            plus-style = syntax "#173a30"
            map-styles = \
              bold purple => syntax "#3f2a5c", \
              bold blue => syntax "#263a66", \
              bold cyan => syntax "#1d4854", \
              bold yellow => syntax "#4f4224"
            syntax-theme = ${palette.name}
        '';
        ".config/eza/theme.yml".text = ''
          # Generated from config/theme/default.nix — do not edit by hand.
          colourful: true

          filekinds:
            normal: {foreground: "${c palette.subtext1}"}
            directory: {foreground: "${c palette.blue}"}
            symlink: {foreground: "${c palette.sky}"}
            pipe: {foreground: "${c palette.overlay1}"}
            block_device: {foreground: "${c palette.maroon}"}
            char_device: {foreground: "${c palette.maroon}"}
            socket: {foreground: "${c palette.surface2}"}
            special: {foreground: "${c palette.mauve}"}
            executable: {foreground: "${c palette.green}"}
            mount_point: {foreground: "${c palette.sapphire}"}

          perms:
            user_read: {foreground: "${c palette.text}"}
            user_write: {foreground: "${c palette.yellow}"}
            user_execute_file: {foreground: "${c palette.green}"}
            user_execute_other: {foreground: "${c palette.green}"}
            group_read: {foreground: "${c palette.subtext1}"}
            group_write: {foreground: "${c palette.yellow}"}
            group_execute: {foreground: "${c palette.green}"}
            other_read: {foreground: "${c palette.subtext0}"}
            other_write: {foreground: "${c palette.yellow}"}
            other_execute: {foreground: "${c palette.green}"}
            special_user_file: {foreground: "${c palette.mauve}"}
            special_other: {foreground: "${c palette.surface2}"}
            attribute: {foreground: "${c palette.subtext0}"}

          size:
            major: {foreground: "${c palette.subtext0}"}
            minor: {foreground: "${c palette.sky}"}
            number_byte: {foreground: "${c palette.text}"}
            number_kilo: {foreground: "${c palette.subtext1}"}
            number_mega: {foreground: "${c palette.blue}"}
            number_giga: {foreground: "${c palette.mauve}"}
            number_huge: {foreground: "${c palette.mauve}"}
            unit_byte: {foreground: "${c palette.subtext0}"}
            unit_kilo: {foreground: "${c palette.blue}"}
            unit_mega: {foreground: "${c palette.mauve}"}
            unit_giga: {foreground: "${c palette.mauve}"}
            unit_huge: {foreground: "${c palette.sapphire}"}

          users:
            user_you: {foreground: "${c palette.text}"}
            user_root: {foreground: "${c palette.red}"}
            user_other: {foreground: "${c palette.mauve}"}
            group_yours: {foreground: "${c palette.subtext1}"}
            group_other: {foreground: "${c palette.overlay1}"}
            group_root: {foreground: "${c palette.red}"}

          links:
            normal: {foreground: "${c palette.sky}"}
            multi_link_file: {foreground: "${c palette.sapphire}"}

          git:
            new: {foreground: "${c palette.green}"}
            modified: {foreground: "${c palette.yellow}"}
            deleted: {foreground: "${c palette.red}"}
            renamed: {foreground: "${c palette.teal}"}
            typechange: {foreground: "${c palette.pink}"}
            ignored: {foreground: "${c palette.overlay1}"}
            conflicted: {foreground: "${c palette.maroon}"}

          git_repo:
            branch_main: {foreground: "${c palette.text}"}
            branch_other: {foreground: "${c palette.mauve}"}
            git_clean: {foreground: "${c palette.green}"}
            git_dirty: {foreground: "${c palette.red}"}

          security_context:
            colon: {foreground: "${c palette.overlay1}"}
            user: {foreground: "${c palette.subtext1}"}
            role: {foreground: "${c palette.mauve}"}
            typ: {foreground: "${c palette.surface2}"}
            range: {foreground: "${c palette.mauve}"}

          file_type:
            image: {foreground: "${c palette.yellow}"}
            video: {foreground: "${c palette.red}"}
            music: {foreground: "${c palette.green}"}
            lossless: {foreground: "${c palette.teal}"}
            crypto: {foreground: "${c palette.surface2}"}
            document: {foreground: "${c palette.text}"}
            compressed: {foreground: "${c palette.pink}"}
            temp: {foreground: "${c palette.maroon}"}
            compiled: {foreground: "${c palette.sapphire}"}
            build: {foreground: "${c palette.surface2}"}
            source: {foreground: "${c palette.blue}"}

          punctuation: {foreground: "${c palette.overlay1}"}
          date: {foreground: "${c palette.yellow}"}
          inode: {foreground: "${c palette.subtext0}"}
          blocks: {foreground: "${c palette.overlay2}"}
          header: {foreground: "${c palette.text}"}
          octal: {foreground: "${c palette.teal}"}
          flags: {foreground: "${c palette.mauve}"}

          symlink_path: {foreground: "${c palette.sky}"}
          control_char: {foreground: "${c palette.sapphire}"}
          broken_symlink: {foreground: "${c palette.red}"}
          broken_path_overlay: {foreground: "${c palette.surface2}"}
        '';
      };
      programs.zsh = {
        enable = true;
        dotDir = config.home.homeDirectory;
        enableCompletion = true;
        defaultKeymap = "viins";
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        history = {
          size = 100000;
          save = 100000;
          share = true;
        };
        shellAliases =
          extraAliases
          // lib.optionalAttrs (config.modules ? tv && config.modules.tv.enable) {
            f = "tv";
          }
          // {
            reload = "source ~/.zshrc";
          };
        # devpod's ssh server inherits home-manager's __HM_*_SOURCED guards
        # from the agent env, which makes hm-session-vars.sh early-return and
        # leave PATH without the home-manager profile. Reset the guards in
        # .zshenv (runs for every zsh) and re-source the session variables.
        envExtra = ''
          unset __HM_SESS_VARS_SOURCED __HM_ZSH_SESS_VARS_SOURCED
          . "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"
        '';
        initContent = lib.mkMerge [
          (lib.mkOrder 600 sharedFunctions)
          (lib.mkOrder 900 zshExtra)
        ];
      };
    };
in
{
  nixconf.modules.nixos.shell =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.shell.enable = lib.mkEnableOption "Shell (Zsh + env)";
      config = lib.mkIf config.modules.shell.enable {
        programs.zsh.enable = true;
        programs.git.enable = true;
        # xdg.mimeApps takes ownership of mimeapps.list; desktops write their own
        # before nixconf does, so back the existing one up instead of failing.
        home-manager.backupFileExtension = "backup";
        # zsh is the managed shell: make it the login shell too. Otherwise tmux
        # (and anything that falls back to the passwd shell) spawns bash and
        # $SHELL stays wrong.
        users.users.${config.modules.users.userName}.shell = pkgs.zsh;
        environment.systemPackages = with pkgs; [ git ];
        home-manager.users = lib.genAttrs config.modules.users.homeUsers (
          _: mkShellCfg (baseAliases // lanAliases // nixAliases // nixosAliases)
        );
      };
    };

  nixconf.modules.homeManager.shell =
    args@{
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.shell = {
        enable = lib.mkEnableOption "Shell (Zsh + env)";
        hmProfile = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Standalone home-manager profile key (username@profile) that the hm/hmb/hmc aliases switch/build against.";
        };
        nixconfPath = lib.mkOption {
          type = lib.types.str;
          default = "${config.home.homeDirectory}/repos/personal/nixconf";
          description = "Absolute path to the nixconf checkout (exports $NIXCONF and backs the editable opencode/git symlinks). Override when install.sh cloned elsewhere.";
        };
      };
      config = lib.mkIf config.modules.shell.enable (
        let
          aliases =
            baseAliases
            // lanAliases
            // nixAliases
            // lib.optionalAttrs (config.modules.shell.hmProfile != null) (
              hmAliases config.modules.shell.hmProfile
            )
            // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin (darwinAliases // darwinRemoteAliases);
        in
        lib.mkMerge [
          (mkShellCfg aliases args)
          {
            # Standalone home-manager cannot change the OS login shell (that
            # needs sudo + /etc/shells + chsh, deliberately out of scope for
            # HM), so on non-NixOS hosts the passwd shell stays bash and
            # tmux (or anything that falls back to the passwd/default shell)
            # spawns bash. Bridge it: an interactive bash exec's straight into zsh,
            # so every terminal and every restored tmux pane lands in zsh —
            # purely declaratively, no chsh/sudo. NixOS doesn't need this:
            # the shell module already sets users.users.<name>.shell = zsh.
            programs.bash = {
              enable = true;
              initExtra = lib.mkAfter ''
                if [[ -n $PS1 && -z $BASH_EXECUTION_STRING && -z $TMUX_IS_BASH_BRIDGED ]]; then
                  export TMUX_IS_BASH_BRIDGED=1
                  exec "${pkgs.zsh}/bin/zsh"
                fi
              '';
            };
          }
        ]
      );
    };
}
