return {
    "stevearc/oil.nvim",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
        delete_to_trash = true,
        view_options = { show_hidden = true },
        keymaps = {
            ["<C-h>"] = false,
            ["<C-l>"] = false,
        },
    },
}
