return {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
        explorer = { enabled = false },
        picker = {
            enabled = true,
            sources = {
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
