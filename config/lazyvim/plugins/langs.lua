-- Filetype detection + PATH-driven format/lint wiring.
--
-- nixconf no longer installs formatters, linters or LSPs. The binaries come
-- from the repo's devenv (devenv/editor/* or languages.*); conform and
-- nvim-lint skip any tool that is not on $PATH, so these maps are safe in every
-- repository and activate automatically inside a devenv shell.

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
		opts = {
			linters = {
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
			},
			linters_by_ft = {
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
			},
		},
	},
}
