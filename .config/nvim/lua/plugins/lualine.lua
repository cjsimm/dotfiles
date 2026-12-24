return {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
        local colors = require("config.seashells")
        local theme = vim.deepcopy(require("lualine.themes.solarized-osaka"))
        local modes = {
            normal = colors.cyan,
            insert = colors.seafoam,
            visual = colors.lavender,
            replace = colors.coral,
            command = colors.amber,
            terminal = colors.muted,
        }
        for mode, bg in pairs(modes) do
            theme[mode].a = { fg = colors.canvas, bg = bg, gui = "bold" }
        end
        theme.normal.b = { fg = colors.bright, bg = colors.selected, gui = "bold" }
        theme.normal.c = { fg = colors.secondary, bg = colors.chrome }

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
                lualine_b = {
                    { "branch", icon = "", cond = function() return vim.o.columns >= 80 end },
                },
                lualine_c = {
                    { "filename", path = 1, color = { fg = colors.sand, gui = "bold" } },
                    "diagnostics",
                },
                lualine_x = {
                    "diff",
                    -- Keep space for pending keys even when %S is empty so scrolling doesn't shift the path.
                    { "%4(%S%)", padding = { right = 1 }, color = { fg = colors.amber, gui = "bold" } },
                    { "filetype", icon_only = true, padding = 0 },
                    "location",
                },
                lualine_y = {},
                lualine_z = {},
            },
        })
    end,
}
