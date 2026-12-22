-- Keep Neovim splits and Herdr panes on the same Ctrl-h/j/k/l navigation
-- plane. Herdr forwards these chords to Neovim when it is foregrounded; at a
-- Neovim split edge this module hands focus back to the adjacent Herdr pane.
--
-- Outside Herdr, retain the existing vim-tmux-navigator behavior when tmux is
-- present, and otherwise use ordinary Neovim window navigation.
local M = {}
local directions = { left = "h", down = "j", up = "k", right = "l" }

local function ui_pid()
	for _, ui in ipairs(vim.api.nvim_list_uis()) do
		local client = vim.api.nvim_get_chan_info(ui.chan).client
		if client and client.name == "nvim-tui" and client.attributes and client.attributes.pid then
			return client.attributes.pid
		end
	end
	return vim.fn.getpid()
end

-- Called directly over RPC: never recurse through the mapped key or old Herdr callback.
function M.app_move(direction, pid)
	if not directions[direction] or pid ~= ui_pid() then
		return "unsupported"
	end
	if vim.api.nvim_get_mode().mode ~= "n" then
		return "passthrough"
	end
	if vim.api.nvim_win_get_config(0).relative ~= "" then
		return "unsupported"
	end
	local previous = vim.api.nvim_get_current_win()
	vim.cmd("wincmd " .. directions[direction])
	return vim.api.nvim_get_current_win() == previous and "edge" or "moved"
end

local function listen()
	local id = vim.env.HC_TERMINAL_ID
	if not id or not id:match("^t[0-9a-z]+$") or vim.env.TMUX or vim.env.HERDR_PANE_ID then
		return
	end
	local dir = vim.fn.expand("~/.cache/herdr-nvim-navigation")
	vim.fn.mkdir(dir, "p", 448)
	local stat = vim.uv.fs_lstat(dir)
	if not stat or stat.type ~= "directory" or stat.uid ~= vim.uv.getuid() or bit.band(stat.mode, 511) ~= 448 then
		vim.notify("Herdr navigation requires a private, owned directory: " .. dir, vim.log.levels.WARN)
		return
	end
	local socket = ("%s/%s-%d.sock"):format(dir, id, ui_pid())
	if vim.tbl_contains(vim.fn.serverlist(), socket) then
		return
	end
	-- Never remove a pre-existing endpoint: it may belong to another editor.
	local ok, err = pcall(vim.fn.serverstart, socket)
	if not ok then
		vim.notify("Herdr navigation RPC: " .. tostring(err), vim.log.levels.WARN)
	end
end

local tmux_directions = {
	left = "Left",
	down = "Down",
	up = "Up",
	right = "Right",
}

local function focus_herdr(direction)
	local herdr = vim.env.HERDR_BIN_PATH
	if not herdr or herdr == "" then
		herdr = "herdr"
	end

	vim.system({ herdr, "pane", "focus", "--direction", direction, "--current" }, { detach = true })
end

local function navigate(wincmd, direction)
	local previous_window = vim.api.nvim_get_current_win()
	vim.cmd("wincmd " .. wincmd)
	if vim.api.nvim_get_current_win() ~= previous_window then
		return
	end

	if vim.env.HERDR_PANE_ID and vim.env.HERDR_PANE_ID ~= "" then
		focus_herdr(direction)
	elseif vim.env.TMUX and vim.env.TMUX ~= "" then
		pcall(vim.cmd, "TmuxNavigate" .. tmux_directions[direction])
	end
end

function M.setup()
	listen()
	vim.api.nvim_create_autocmd("UIEnter", {
		group = vim.api.nvim_create_augroup("HerdrNavigation", { clear = true }),
		callback = listen,
	})
	local mappings = {
		{ "<C-h>", "h", "left" },
		{ "<C-j>", "j", "down" },
		{ "<C-k>", "k", "up" },
		{ "<C-l>", "l", "right" },
	}

	for _, mapping in ipairs(mappings) do
		vim.keymap.set("n", mapping[1], function()
			navigate(mapping[2], mapping[3])
		end, { desc = "Navigate " .. mapping[3] .. " (Neovim/Herdr)", noremap = true, silent = true })
	end
end

return M
