return {
    {
        "esmuellert/codediff.nvim",
        cmd = "CodeDiff",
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
