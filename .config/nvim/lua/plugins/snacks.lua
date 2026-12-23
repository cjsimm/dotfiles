return {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
        explorer = { enabled = true },
        picker = {
            enabled = true,
            sources = {
                explorer = {
                    hidden = true,
                    ignored = true,
                    win = { list = { keys = {
                        ["-"] = "explorer_up",
                        ["<c-j>"] = false,
                        ["<c-k>"] = false,
                    } } },
                    on_show = function(picker)
                        local main = picker.main
                        local buf = vim.api.nvim_win_get_buf(main)
                        local name = vim.api.nvim_buf_get_name(buf)
                        if #vim.fn.getbufinfo({ buflisted = 1 }) > 1 or vim.bo[buf].modified then
                            return
                        end
                        if name ~= "" and vim.fn.isdirectory(name) == 0 then
                            return
                        end
                        picker.layout:maximize()
                        picker.opts.jump.close = true
                        picker.list.win:on({ "BufEnter", "WinEnter" }, function()
                            vim.schedule(function()
                                if picker.closed or vim.api.nvim_get_current_win() ~= main then
                                    return
                                end
                                local file = vim.api.nvim_buf_get_name(0)
                                if vim.bo.buftype == "" and file ~= "" and vim.fn.isdirectory(file) == 0 then
                                    picker:close()
                                else
                                    picker:focus()
                                end
                            end)
                        end)
                    end,
                },
                buffers = {
                    filter = { filter = function(item)
                        local buf = item.buf
                        return item.name ~= "" or vim.bo[buf].modified
                            or vim.api.nvim_buf_line_count(buf) > 1
                            or vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] ~= ""
                    end },
                },
                files = { hidden = true, ignored = true, follow = true },
                grep = { hidden = true, follow = true },
                undo = {
                    win = { input = { keys = {
                        ["<CR>"] = { "yank_add", mode = { "n", "i" } },
                        ["<C-CR>"] = { "confirm", mode = { "n", "i" } },
                    } } },
                },
            },
        },
        statuscolumn = { enabled = true },
        indent = { enabled = true, animate = { enabled = false } },
        words = { enabled = true },
        notifier = { enabled = true },
    },
    config = function(_, opts)
        require("snacks").setup(opts)
        local pick = Snacks.picker
        vim.keymap.set("n", "<leader>ff", pick.files, { desc = "Find files" })
        vim.keymap.set("n", "<leader>fd", pick.git_status, { desc = "Git changes" })
        vim.keymap.set("n", "<leader>fg", pick.grep, { desc = "Live grep" })
        vim.keymap.set("n", "<leader>fb", pick.buffers, { desc = "Buffers" })
        vim.keymap.set("n", "<leader>fh", pick.help, { desc = "Help tags" })
        vim.keymap.set("n", "<leader>fs", pick.lsp_symbols, { desc = "Document symbols" })
        vim.keymap.set("n", "<leader>fu", pick.undo, { desc = "Undo history" })
        vim.keymap.set("n", "<leader>fr", pick.resume, { desc = "Resume picker" })
        vim.keymap.set("n", "<leader>gh", pick.git_diff, { desc = "Git hunks" })
    end,
}
