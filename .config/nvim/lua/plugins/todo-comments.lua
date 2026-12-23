return {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
        { "<leader>ft", function() Snacks.picker.todo_comments() end, desc = "Find TODO comments" },
        { "]t", function() require("todo-comments").jump_next() end, desc = "Next TODO comment" },
        { "[t", function() require("todo-comments").jump_prev() end, desc = "Previous TODO comment" },
    },
    lazy = false,
}
