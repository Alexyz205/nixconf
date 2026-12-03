-- Filetype detection + PATH-driven format/lint wiring.
--
-- nixconf no longer installs formatters, linters or LSPs. The binaries come
-- from the repo's devenv (devenv/editor/* or languages.*). conform checks $PATH
-- before running a formatter and the LSP list below is guarded; nvim-lint does
-- not, it spawns blindly and notifies ENOENT, so its map is filtered at load.

-- nvim-lint's linters table loads each definition on demand, so read the real
-- command instead of duplicating the name -> executable mapping.
local function linter_available(name)
	local ok, lint = pcall(require, "lint")
	if not ok then
		return true
	end
	local linter = lint.linters[name]
	local cmd = type(linter) == "table" and linter.cmd or name
	if type(cmd) == "table" then
		cmd = cmd[1]
	end
	-- Leave function commands and unknown linters to nvim-lint.
	if type(cmd) ~= "string" then
		return true
	end
	return vim.fn.executable(cmd) == 1
end

local function filter_linters(by_ft)
	local filtered = {}
	for ft, names in pairs(by_ft) do
		filtered[ft] = vim.tbl_filter(linter_available, names)
	end
	return filtered
end

vim.filetype.add({
	pattern = {
		[".*/%.github/workflows/.*%.yml"] = "yaml.ghaction",
		[".*/%.github/workflows/.*%.yaml"] = "yaml.ghaction",
		[".*/ansible/.*%.ya?ml"] = "yaml.ansible",
		[".*/roles/.*/tasks/.*%.ya?ml"] = "yaml.ansible",
		[".*/playbooks?/.*%.ya?ml"] = "yaml.ansible",
	},
	extension = { ino = "cpp" },
})

return {
	{
		"stevearc/conform.nvim",
		optional = true,
		opts = {
			formatters_by_ft = {
				c = { "clang-format" },
				cpp = { "clang-format" },
				cmake = { "gersemi" },
				sh = { "shfmt" },
				bash = { "shfmt" },
				nix = { "nixfmt" },
				lua = { "stylua" },
				python = { "ruff_format" },
				terraform = { "terraform_fmt" },
				tf = { "terraform_fmt" },
				json = { "prettierd" },
				yaml = { "prettierd" },
				["yaml.ghaction"] = { "prettierd" },
				["yaml.ansible"] = { "prettierd" },
				toml = { "taplo" },
				markdown = { "prettierd" },
				["markdown.mdx"] = { "prettierd" },
			},
		},
	},
	{
		"mfussenegger/nvim-lint",
		optional = true,
		opts = function(_, opts)
			opts.linters = vim.tbl_deep_extend("force", opts.linters or {}, {
				gersemi = {
					cmd = "gersemi",
					args = { "--check" },
					stdin = false,
					stream = "stderr",
					ignore_exitcode = true,
					parser = function(output, _bufnr)
						local diagnostics = {}
						for line in output:gmatch("[^\r\n]+") do
							if line:match("would be reformatted") then
								table.insert(diagnostics, {
									lnum = 0,
									col = 0,
									source = "gersemi",
									severity = vim.diagnostic.severity.WARN,
									message = "cmake file would be reformatted",
								})
							end
						end
						return diagnostics
					end,
				},
			})
			opts.linters_by_ft = filter_linters(vim.tbl_deep_extend("force", opts.linters_by_ft or {}, {
				sh = { "shellcheck" },
				bash = { "shellcheck" },
				nix = { "statix", "deadnix" },
				yaml = { "yamllint" },
				["yaml.ghaction"] = { "actionlint", "yamllint" },
				["yaml.ansible"] = { "ansible_lint", "yamllint" },
				lua = { "luacheck" },
				markdown = { "markdownlint-cli2" },
				python = { "ruff" },
				dockerfile = { "hadolint" },
				terraform = { "tflint", "terraform_validate" },
				tf = { "tflint", "terraform_validate" },
				cmake = { "gersemi" },
			}))
		end,
	},
}
