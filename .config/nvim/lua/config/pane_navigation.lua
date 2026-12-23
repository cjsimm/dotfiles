-- Try Neovim splits first, then hand off to Herdr, tmux or Rex.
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

local function move_window(wincmd, from_app)
	local previous = vim.api.nvim_get_current_win()
	-- Snacks renders the sidebar list in a float over a real split.
	local floating = vim.api.nvim_win_get_config(previous).relative ~= ""
	local explorer = floating and Snacks and Snacks.picker.get({ source = "explorer" })[1]
	if explorer and previous == explorer.list.win.win then
		if wincmd ~= "l" or explorer.layout.opts.fullscreen then
			return "edge"
		end
		vim.api.nvim_set_current_win(explorer.main)
	elseif floating and from_app then
		return "unsupported"
	else
		vim.cmd("wincmd " .. wincmd)
	end
	return vim.api.nvim_get_current_win() == previous and "edge" or "moved"
end

-- Called directly over RPC: never recurse through the mapped key or old Herdr callback.
function M.app_move(direction, pid)
	if not directions[direction] or pid ~= ui_pid() then
		return "unsupported"
	end
	if vim.api.nvim_get_mode().mode ~= "n" then
		return "passthrough"
	end
	return move_window(directions[direction], true)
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
	if move_window(wincmd) ~= "edge" then
		return
	end

	if vim.env.HERDR_PANE_ID and vim.env.HERDR_PANE_ID ~= "" then
		focus_herdr(direction)
	elseif vim.env.TMUX and vim.env.TMUX ~= "" then
		pcall(vim.cmd, "TmuxNavigate" .. tmux_directions[direction])
	elseif vim.env.REX_BLOCK and vim.env.REX_BLOCK ~= "" then
		vim.system({ "rex", "--autostart=false", "focus", direction, "--wrap" })
	end
end

function M.setup()
	listen()
	vim.api.nvim_create_autocmd("UIEnter", {
		group = vim.api.nvim_create_augroup("PaneNavigation", { clear = true }),
		callback = listen,
	})
	local mappings = {
		{ "<C-h>", "h", "left" },
		{ "<C-j>", "j", "down" },
		{ "<C-k>", "k", "up" },
		{ "<C-l>", "l", "right" },
	}

	for _, mapping in ipairs(mappings) do
		local function move()
			navigate(mapping[2], mapping[3])
		end
		vim.keymap.set("n", mapping[1], move, { desc = "Navigate " .. mapping[3] .. " (split or pane)", silent = true })
		vim.api.nvim_create_autocmd("FileType", {
			group = "PaneNavigation",
			pattern = "netrw",
			callback = function(event)
				-- Netrw installs its buffer mappings after FileType.
				vim.schedule(function()
					if vim.api.nvim_buf_is_valid(event.buf) then
						vim.keymap.set("n", mapping[1], move, { buffer = event.buf, silent = true })
					end
				end)
			end,
		})
	end
end

return M
