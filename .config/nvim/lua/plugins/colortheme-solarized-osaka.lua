return {
    "craftzdog/solarized-osaka.nvim",
    lazy = false,
    priority = 1100,
    config = function()
        require("solarized-osaka").setup({
            transparent = true,
            on_highlights = function(hl, colors)
                hl.NormalFloat = { fg = colors.fg, bg = colors.bg_float }
                hl.FloatBorder = { fg = colors.base01, bg = colors.bg_float }
                hl.FloatTitle = { fg = colors.cyan, bg = colors.bg_float, bold = true }
                hl.BlinkCmpMenu = "NormalFloat"
                hl.BlinkCmpMenuBorder = "FloatBorder"
                hl.BlinkCmpDocBorder = "FloatBorder"
                hl.SnacksPickerBorder = "FloatBorder"
                hl.SnacksInputNormal = "NormalFloat"
                hl.SnacksInputBorder = "FloatBorder"
                hl.NoiceCmdlinePopupBorder = "FloatBorder"
            end,
        })
        vim.cmd.colorscheme("solarized-osaka")
    end,
}
