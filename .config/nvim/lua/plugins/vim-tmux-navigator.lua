return {
	"christoomey/vim-tmux-navigator",
	lazy = false,
	init = function()
		-- pane_navigation owns Ctrl-h/j/k/l and calls the tmux commands at split edges.
		vim.g.tmux_navigator_no_mappings = 1
	end,
	config = function()
		require("config.pane_navigation").setup()
	end,
}
