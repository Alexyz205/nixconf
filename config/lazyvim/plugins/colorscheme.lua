return {
	{
		"catppuccin",
		opts = {
			flavour = "mocha",
			-- Keep in sync with config/theme/vice.nix (Vice City).
			color_overrides = {
				mocha = {
					rosewater = "#ffd9e8",
					flamingo = "#ff9f8f",
					pink = "#ff6c9b",
					mauve = "#e05ac8",
					red = "#ff5c7a",
					maroon = "#c94f68",
					peach = "#ff9347",
					yellow = "#ffcf5c",
					green = "#4fe0b0",
					teal = "#43d6d0",
					sky = "#6fd6ff",
					sapphire = "#5b8bf5",
					blue = "#6fa2ff",
					lavender = "#b49bff",
					text = "#e8e4f8",
					subtext1 = "#c2bbdd",
					subtext0 = "#a49cc4",
					overlay2 = "#8a82ae",
					overlay1 = "#736b9a",
					overlay0 = "#5d5585",
					surface2 = "#362e57",
					surface1 = "#2a2445",
					surface0 = "#1f1a33",
					base = "#151222",
					mantle = "#100e1c",
					crust = "#0b0a14",
				},
			},
		},
	},
	{
		"LazyVim/LazyVim",
		opts = {
			colorscheme = function()
				require("lazy").load({ plugins = { "catppuccin" } })
				vim.cmd.colorscheme("catppuccin")
			end,
		},
	},
}
