return {
    "craftzdog/solarized-osaka.nvim",
    lazy = false,
    priority = 1100,
    config = function()
        require("solarized-osaka").setup({
            transparent = true,
            on_highlights = function(hl, colors)
                hl.SnacksPickerBorder = { fg = colors.base01, bg = colors.bg_float }
                hl.SnacksInputNormal = "NormalFloat"
                hl.SnacksInputBorder = "FloatBorder"
                hl.NoiceCmdlinePopupBorder = "FloatBorder"
            end,
        })
        vim.cmd.colorscheme("solarized-osaka")
    end,
}
