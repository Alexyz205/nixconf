local opt = vim.opt
local g = vim.g

opt.softtabstop = 2
opt.scrolloff = 8
opt.updatetime = 200

g.snacks_animate = false
-- Extras may be imported from a devenv-provided spec file
-- (plugins/000-devenv.lua), which the import-order lint cannot see.
g.lazyvim_check_order = false

-- Prefer a real host clipboard tool. Containers, SSH hosts and tmux panes
-- without one cannot reach the host clipboard, so route yanks through the
-- terminal with OSC 52 instead.
--
-- This must run before any has("clipboard") call: that initializes (and
-- caches) the provider, after which g.clipboard is silently ignored.
local has_tool = vim.fn.executable("pbcopy") == 1
	or (vim.env.WAYLAND_DISPLAY ~= nil and vim.fn.executable("wl-copy") == 1)
	or (vim.env.DISPLAY ~= nil and (vim.fn.executable("xclip") == 1 or vim.fn.executable("xsel") == 1))

if not has_tool then
	g.clipboard = "osc52"
	opt.clipboard = "unnamedplus"
end

-- GitLab instances glab is logged in to. Kept here so the dashboard panes and
-- the gitlab.nvim spec share one list.
g.nixconf_gitlab_hosts = { "git.dxyz.pro", "gitlab.alexyz.org" }

-- Keep swap files for crash recovery, but out of the project tree.
local swapdir = vim.fn.stdpath("state") .. "/swap"
vim.fn.mkdir(swapdir, "p")
opt.directory = swapdir .. "//"

-- A global colorcolumn is noisy in JSON/TOML; only show it for code/prose.
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("nixconf_colorcolumn", { clear = true }),
	pattern = {
		"c",
		"cpp",
		"cuda",
		"go",
		"lua",
		"nix",
		"python",
		"rust",
		"sh",
		"bash",
		"zsh",
		"terraform",
		"hcl",
		"cmake",
		"dockerfile",
		"yaml.ansible",
		"markdown",
		"gitcommit",
	},
	callback = function()
		vim.opt_local.colorcolumn = "80"
	end,
})

-- No installed plugin needs luarocks, and it trips `checkhealth lazy`.
require("lazy.core.config").options.rocks.enabled = false
