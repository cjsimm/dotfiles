return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
        preset = "modern",
        delay = 350,
        -- Leave native prefixes such as g and 3d visible in Lualine.
        triggers = { { "<leader>", mode = { "n", "x" } } },
        icons = { mappings = false },
        spec = {
            { "<leader>a", group = "AI", mode = { "n", "x" } },
            { "<leader>c", group = "Code", mode = { "n", "x" } },
            { "<leader>f", group = "Find" },
            { "<leader>g", group = "Git" },
            { "<leader>m", group = "Markdown" },
            { "<leader>p", group = "Project" },
            { "<leader>r", group = "Rename" },
            { "<leader>s", group = "Substitute / split" },
            { "<leader>t", group = "Toggle" },
            { "<leader>y", group = "Yank" },
        },
    },
}
