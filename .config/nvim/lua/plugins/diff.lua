return {
    {
        "esmuellert/codediff.nvim",
        cmd = "CodeDiff",
        init = function()
            vim.api.nvim_create_autocmd("User", {
                pattern = "CodeDiffRender",
                callback = function(event)
                    -- CodeDiff disables wrapping again on every render.
                    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(event.data.tabpage)) do
                        local buf = vim.api.nvim_win_get_buf(win)
                        if buf == event.data.original_bufnr or buf == event.data.modified_bufnr then
                            vim.wo[win].wrap = true
                            vim.wo[win].linebreak = true
                        end
                    end
                end,
            })
        end,
        opts = {
            explorer = { width = 50, view_mode = "tree", auto_open_on_cursor = true, line_stats = { enabled = true } },
            diff = { compact = true, compact_context_lines = 8, compact_sync_folds = true },
        },
        keys = {
            { "<leader>gd", "<cmd>CodeDiff<cr>", desc = "Git: Review changes" },
            { "<leader>gl", "<cmd>CodeDiff history %<cr>", desc = "Git: File history" },
            { "<leader>gL", "<cmd>CodeDiff history<cr>", desc = "Git: Repository history" },
        },
    },
    {
        "nvim-mini/mini.diff",
        main = "mini.diff",
        event = "BufReadPre",
        opts = {
            -- Gitsigns owns the gutter and hunk navigation.
            view = { style = "sign", signs = { add = "", change = "", delete = "" }, priority = 0 },
            mappings = {
                apply = "", reset = "", textobject = "",
                goto_first = "", goto_prev = "", goto_next = "", goto_last = "",
            },
        },
    },
}
