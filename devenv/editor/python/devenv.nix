# Python editor tooling only. Do not enable languages.python: the interpreter
# belongs to the project/toolchain image.
#
# Importing this module also opts the repo into LazyVim's dap.core + test.core
# extras. nixconf keeps the Neovim client plugin-agnostic: the specs below are
# generated here, pinned to Nix store paths, and exported through
# NIXCONF_LAZYVIM_PLUGINS for config/lazyvim/plugins/000-devenv.lua to load.
{ pkgs, ... }:
let
  # neotest-python only accepts a neotest.py whose parent directory is named
  # "neotest-python", but nixpkgs installs it as vimplugin-neotest-python-<ver>,
  # so it always raises "neotest.py not found". Relax the check in the plugin.
  neotest-python = pkgs.vimPlugins.neotest-python.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      substituteInPlace $out/lua/neotest-python/base.lua \
        --replace-fail 'vim.endswith(path, ("neotest-python%sneotest.py"):format(lib.files.sep))' \
        'path:match("neotest%-python[^/]*/neotest%.py$") ~= nil'
    '';
  });

  lazyvimSpecs = pkgs.writeText "lazyvim-dap-test-python.lua" ''
    -- lazy.nvim's dev specs (dir + dev = true) load the Lua modules but do not
    -- put the plugin root on the runtimepath, so neotest-python cannot find its
    -- bundled neotest.py. Add it explicitly.
    vim.opt.rtp:append("${neotest-python}")

    local function project_python(root)
      local venv = root .. "/.venv/bin/python"
      if vim.fn.executable(venv) == 1 then
        return { venv }
      end
      local python3 = vim.fn.exepath("python3")
      if python3 ~= "" then
        return { python3 }
      end
      return { "python3" }
    end

    return {
      { import = "lazyvim.plugins.extras.dap.core" },
      { import = "lazyvim.plugins.extras.test.core" },

      { "mfussenegger/nvim-dap", dir = "${pkgs.vimPlugins.nvim-dap}", lazy = true, dev = true, pin = true },
      { "mfussenegger/nvim-dap-python", dir = "${pkgs.vimPlugins.nvim-dap-python}", lazy = true, dev = true, pin = true },
      { "rcarriga/nvim-dap-ui", dir = "${pkgs.vimPlugins.nvim-dap-ui}", lazy = true, dev = true, pin = true },
      { "theHamsta/nvim-dap-virtual-text", dir = "${pkgs.vimPlugins.nvim-dap-virtual-text}", lazy = true, dev = true, pin = true },
      { "nvim-neotest/nvim-nio", dir = "${pkgs.vimPlugins.nvim-nio}", lazy = true, dev = true, pin = true },
      { "nvim-neotest/neotest", dir = "${pkgs.vimPlugins.neotest}", lazy = true, dev = true, pin = true },
      { "nvim-neotest/neotest-python", dir = "${neotest-python}", lazy = true, dev = true, pin = true },

      -- Use the project's virtualenv for tests.
      {
        "nvim-neotest/neotest",
        optional = true,
        opts = function(_, opts)
          local ok, python = pcall(require, "neotest-python")
          if ok then
            opts.adapters = opts.adapters or {}
            table.insert(opts.adapters, python({ python = project_python }))
          end
        end,
      },

      -- debugpy-adapter comes from python3Packages.debugpy below.
      {
        "mfussenegger/nvim-dap",
        optional = true,
        dependencies = {
          {
            "mfussenegger/nvim-dap-python",
            config = function()
              require("dap-python").setup("debugpy-adapter")
            end,
            keys = {
              { "<leader>dPt", function() require("dap-python").test_method() end, desc = "Debug Method" },
              { "<leader>dPc", function() require("dap-python").test_class() end, desc = "Debug Class" },
            },
          },
        },
      },
    }
  '';
in
{
  packages = with pkgs; [
    basedpyright
    ruff
    python3Packages.debugpy
  ];

  env.NIXCONF_LAZYVIM_PLUGINS = "${lazyvimSpecs}";
}
