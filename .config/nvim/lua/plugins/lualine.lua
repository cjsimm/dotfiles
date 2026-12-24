return {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
        local theme = vim.deepcopy(require("lualine.themes.solarized-osaka"))
        theme.normal.a = { fg = "#09141b", bg = "#68d4f1", gui = "bold" }
        theme.normal.b = { fg = "#bbe3ee", bg = "#244b5c", gui = "bold" }
        theme.normal.c = { fg = "#9eabac", bg = "#101f29" }

        local function gutter()
            -- The global bar starts under the leftmost split, even when another split has focus.
            return string.rep(" ", vim.fn.getwininfo(vim.fn.win_getid(1))[1].textoff)
        end

        require("lualine").setup({
            options = {
                theme = theme,
                globalstatus = true,
                ignore_focus = { "snacks_picker_input", "snacks_picker_list", "snacks_picker_preview" },
                section_separators = { left = "", right = "" },
                component_separators = "",
            },
            sections = {
                lualine_a = { { gutter, padding = 0, color = theme.normal.c }, "mode" },
                lualine_b = { { "branch", icon = "" } },
                lualine_c = {
                    { "filename", path = 1, color = { fg = "#deb88d", gui = "bold" } },
                    "diagnostics",
                },
                lualine_x = { "diff", { "filetype", icon_only = true, padding = 0 }, "location" },
                lualine_y = {},
                lualine_z = {},
            },
        })
    end,
}
