-- Zen mode comes from snacks.nvim (already in LazyVim); only width and a short key are set here.
return {
	"folke/snacks.nvim",
	keys = {
		{ "<leader>z", function() Snacks.zen() end, desc = "Zen mode" },
	},
	opts = {
		zen = {
			toggles = { dim = false },
			win = { width = 100 },
		},
	},
}
