package.path = vim.fn.getcwd() .. "/.config/nvim/lua/?.lua;" .. package.path
local nav = require("config.herdr_navigation")
local pid = vim.fn.getpid()
assert(nav.app_move("left", pid) == "edge")
vim.cmd("vsplit")
assert(nav.app_move("right", pid) == "moved")
assert(nav.app_move("right", pid) == "edge")
assert(nav.app_move("wrong", pid) == "unsupported")
assert(nav.app_move("left", pid + 1) == "unsupported")

vim.env.HC_TERMINAL_ID = nil
vim.env.HERDR_PANE_ID = "w1:p1"
vim.env.TMUX = nil
local calls = {}
vim.system = function(args)
	table.insert(calls, args)
end
nav.setup()
local mapping = vim.fn.maparg("<C-l>", "n", false, true)
mapping.callback()
assert(calls[1][2] == "pane" and calls[1][3] == "focus")
vim.env.HERDR_PANE_ID = nil
vim.env.TMUX = "test"
vim.api.nvim_create_user_command("TmuxNavigateRight", function()
	calls.tmux = true
end, {})
mapping.callback()
assert(calls.tmux)
print("Neovim movement, edge results and original Herdr/tmux fallbacks passed")
vim.cmd("qa!")
