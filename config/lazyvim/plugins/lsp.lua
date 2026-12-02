-- Enable LSP servers only when their binary is on $PATH.
--
-- nixconf no longer installs language servers or LazyVim language extras. The
-- repo's devenv provides the binaries (devenv/editor/* or languages.*.lsp), and
-- LazyVim core already supplies the shared capabilities, keymaps and diagnostics
-- through nvim-lspconfig's `*` config. Adding a server here only makes LazyVim
-- call `vim.lsp.enable`; Neovim skips it when the command is missing.

-- server (nvim-lspconfig name) -> executable
local servers = {
	ansiblels = "ansible-language-server",
	bashls = "bash-language-server",
	basedpyright = "basedpyright-langserver",
	clangd = "clangd",
	dockerls = "docker-langserver",
	docker_compose_language_service = "docker-compose-langserver",
	gopls = "gopls",
	helm_ls = "helm_ls",
	jsonls = "vscode-json-language-server",
	lua_ls = "lua-language-server",
	marksman = "marksman",
	neocmake = "neocmakelsp",
	nixd = "nixd",
	ruff = "ruff",
	rust_analyzer = "rust-analyzer",
	taplo = "taplo",
	terraformls = "terraform-ls",
	yamlls = "yaml-language-server",
}

return {
	{
		"neovim/nvim-lspconfig",
		opts = function(_, opts)
			opts.servers = opts.servers or {}
			for server, exe in pairs(servers) do
				if vim.fn.executable(exe) == 1 then
					opts.servers[server] = opts.servers[server] or {}
				end
			end

			-- LazyVim core always enables lua_ls; turn it off when nixconf runs
			-- without a devenv that provides it.
			if vim.fn.executable(servers.lua_ls) == 0 then
				opts.servers.lua_ls = { enabled = false }
			end
		end,
	},
}
