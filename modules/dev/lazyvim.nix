{
  inputs,
  lib,
  ...
}:
let
  lazyvimAliases = {
    v = "nvim";
  };

  lazyvimOptions = {
    enable = lib.mkEnableOption "LazyVim";
  };

  homeCfg =
    { pkgs }:
    {
      programs.zsh.shellAliases = lazyvimAliases;
      programs.lazyvim = {
        enable = true;
        pluginSource = "nixpkgs";
        # Core CLI deps (git, ripgrep, fd, lazygit, fzf, curl) are provided by the
        # packages, tmux, git and lazygit modules; skip LazyVim's own copies.
        installCoreDependencies = false;

        # Language-agnostic extras only. Language support (LSP, formatter,
        # linter, debugger, test adapter) is provided by the repo's devenv and
        # discovered on $PATH by config/lazyvim/plugins/{lsp,langs}.lua.
        extras = {
          coding.blink.enable = true;
          editor.snacks-picker.enable = true;
          util.octo.enable = true;
          ui = {
            indent-blankline.enable = true;
            treesitter-context.enable = true;
          };
        };

        # Treesitter grammars are compiled .so files, not PATH binaries, so they
        # cannot be supplied by devenv. Keep a small base set here.
        treesitterParsers = with pkgs.vimPlugins.nvim-treesitter-parsers; [
          bash
          c
          cmake
          cpp
          comment
          diff
          dockerfile
          git_config
          git_rebase
          gitattributes
          gitcommit
          gitignore
          json
          lua
          luadoc
          markdown
          markdown_inline
          nix
          python
          query
          regex
          toml
          vim
          vimdoc
          yaml
        ];

        configFiles = toString ../../config/lazyvim;

        # Not in LazyVim's plugin manifest, so lazy.nvim would clone these at
        # runtime. Point it at the pinned nixpkgs packages instead.
        plugins.nix_pinned = ''
          return {
            { "mikavilpas/yazi.nvim", dir = "${pkgs.vimPlugins.yazi-nvim}", dev = true, pin = true },
            { "christoomey/vim-tmux-navigator", dir = "${pkgs.vimPlugins.vim-tmux-navigator}", dev = true, pin = true },
            { "rafamadriz/friendly-snippets", dir = "${pkgs.vimPlugins.friendly-snippets}", lazy = true, dev = true, pin = true },
          }
        '';
      };
    };
in
{
  flake-file.inputs.lazyvim = {
    url = "github:pfassina/lazyvim-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  nixconf.modules.nixos.lazyvim =
    {
      config,
      pkgs,
      ...
    }:
    {
      options.modules.lazyvim = lazyvimOptions;
      config = lib.mkIf config.modules.lazyvim.enable {
        # Unlike the other NixOS->home-manager bridges (which call their cfg
        # function directly), lazyvim also has to pull in the upstream
        # home-manager module, so the module value is `imports` merged with the
        # cfg attrset.
        home-manager.users = lib.genAttrs config.modules.users.homeUsers (
          _:
          {
            imports = [ inputs.lazyvim.homeManagerModules.default ];
          }
          // homeCfg { inherit pkgs; }
        );
      };
    };

  nixconf.modules.homeManager.lazyvim =
    {
      config,
      lazyvim,
      pkgs,
      ...
    }:
    {
      imports = [ lazyvim.homeManagerModules.default ];
      options.modules.lazyvim = lazyvimOptions;
      config = lib.mkIf config.modules.lazyvim.enable (homeCfg {
        inherit pkgs;
      });
    };
}
