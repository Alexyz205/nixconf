return {
	{
		"lukas-reineke/indent-blankline.nvim",
		opts = {
			enabled = true,
			debounce = 200,
			viewport_buffer = { min = 30 },
			indent = {
				char = "│",
				tab_char = "│",
				-- Rainbow guides per indent level. The Rainbow* and IblScope groups
				-- are defined in the config hook below from the catppuccin palette,
				-- so they always exist when ibl validates them at setup.
				highlight = {
					"RainbowRed",
					"RainbowYellow",
					"RainbowBlue",
					"RainbowOrange",
					"RainbowGreen",
					"RainbowViolet",
					"RainbowCyan",
				},
				smart_indent_cap = true,
				priority = 1,
				repeat_linebreak = true,
			},
			whitespace = {
				highlight = {
					"RainbowRed",
					"RainbowYellow",
					"RainbowBlue",
					"RainbowOrange",
					"RainbowGreen",
					"RainbowViolet",
					"RainbowCyan",
				},
				remove_blankline_trail = true,
			},
			scope = {
				enabled = true,
				show_start = true,
				show_end = true,
				show_exact_scope = true,
				injected_languages = true,
				highlight = "IblScope",
				priority = 1024,
			},
			exclude = {
				filetypes = {
					"help",
					"alpha",
					"dashboard",
					"neo-tree",
					"Trouble",
					"trouble",
					"lazy",
					"mason",
					"notify",
					"toggleterm",
					"lazyterm",
				},
				buftypes = {
					"terminal",
					"nofile",
					"quickfix",
					"prompt",
				},
			},
		},
		config = function(_, opts)
			local hooks = require("ibl.hooks")

			-- Define the indent-guide highlight groups from the catppuccin palette
			-- so they follow the active flavour. Registered as a HIGHLIGHT_SETUP
			-- hook: ibl re-runs it on setup and on every colorscheme change.
			hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
				local ok, pal = pcall(require, "catppuccin.palettes")
				local c = ok and pal.get_palette() or {}

				local rainbow = {
					Red = c.red or "#ed8796",
					Yellow = c.yellow or "#eed49f",
					Blue = c.blue or "#8aadf4",
					Orange = c.peach or "#f5a97f",
					Green = c.green or "#a6da95",
					Violet = c.mauve or "#c6a0f6",
					Cyan = c.teal or "#8bd5ca",
				}
				for name, fg in pairs(rainbow) do
					vim.api.nvim_set_hl(0, "Rainbow" .. name, { fg = fg })
				end
				vim.api.nvim_set_hl(0, "IblScope", { fg = c.lavender or "#b7bdf8" })
			end)

			-- Cleaner look: keep the first indent level as a plain space / tab
			hooks.register(hooks.type.WHITESPACE, hooks.builtin.hide_first_space_indent_level)
			hooks.register(hooks.type.WHITESPACE, hooks.builtin.hide_first_tab_indent_level)

			require("ibl").setup(opts)
		end,
	},
}
