return {
    "craftzdog/solarized-osaka.nvim",
    lazy = false,
    priority = 1100,
    config = function()
        require("solarized-osaka").setup({
            transparent = true,
            on_highlights = function(hl)
                local cyan, amber, coral = "#68d4f1", "#f6c177", "#ed927f"
                local muted, panel = "#87acb4", "#132630"
                local text, border, selected = "#b8c9cd", "#42616f", "#244b5c"

                hl.LineNr = { fg = "#628d98" }
                hl.CursorLineNr = { fg = amber, bold = true }
                hl.SnacksIndent = { fg = "#1a3442", nocombine = true }
                hl.SnacksIndentScope = { fg = "#50a3b5", nocombine = true }
                hl.WinSeparator = { fg = "#304754" }
                hl.Visual = { bg = selected }

                hl.NormalFloat = { fg = text, bg = panel }
                hl.FloatBorder = { fg = border, bg = panel }
                hl.FloatTitle = { fg = cyan, bg = panel, bold = true }
                hl.Pmenu = "NormalFloat"
                hl.PmenuSel = { fg = "#bbe3ee", bg = selected }
                hl.PmenuMatch = { fg = amber, bold = true }
                hl.PmenuSbar = { bg = panel }
                hl.PmenuThumb = { bg = border }

                hl.BlinkCmpMenu = "Pmenu"
                hl.BlinkCmpMenuBorder = "FloatBorder"
                hl.BlinkCmpLabel = { fg = text }
                hl.BlinkCmpLabelMatch = "PmenuMatch"
                hl.BlinkCmpDoc = "NormalFloat"
                hl.BlinkCmpDocBorder = "FloatBorder"
                hl.BlinkCmpDocSeparator = "FloatBorder"
                hl.BlinkCmpSignatureHelp = "NormalFloat"
                hl.BlinkCmpSignatureHelpBorder = "FloatBorder"
                hl.BlinkCmpSignatureHelpActiveParameter = "PmenuMatch"

                hl.SnacksPickerBorder = "FloatBorder"
                hl.SnacksPickerTitle = "FloatTitle"
                hl.SnacksPickerPreviewTitle = "FloatTitle"
                hl.SnacksPickerPrompt = { fg = cyan, bold = true }
                hl.SnacksPickerToggle = { fg = muted, bg = panel }
                hl.SnacksPickerMatch = "PmenuMatch"
                hl.SnacksPickerDir = { fg = muted }
                hl.SnacksPickerTotals = "SnacksPickerDir"
                hl.SnacksPickerFile = { fg = "#deb88d" }
                hl.SnacksInputNormal = "NormalFloat"
                hl.SnacksInputBorder = "FloatBorder"

                hl.NoiceCmdlineIcon = { fg = cyan }
                hl.NoiceCmdlinePopup = "NormalFloat"
                hl.NoiceCmdlinePopupBorder = "FloatBorder"
                hl.NoiceCmdlinePopupTitleCmdline = "FloatTitle"
                hl.NoicePopupmenuMatch = "PmenuMatch"

                local severity = { Error = coral, Warn = amber, Info = cyan, Hint = muted }
                for level, color in pairs(severity) do
                    hl["DiagnosticLabel" .. level:upper()] = { fg = color, bold = true }
                    hl["DiagnosticFloating" .. level] = "NormalFloat"
                    hl["SnacksNotifier" .. level] = "NormalFloat"
                    hl["SnacksNotifierBorder" .. level] = "FloatBorder"
                    hl["SnacksNotifierIcon" .. level] = { fg = color }
                    hl["SnacksNotifierTitle" .. level] = "DiagnosticLabel" .. level:upper()
                end

                hl["@keyword"] = { fg = coral, italic = true }
                hl["@keyword.function"] = { fg = coral, bold = true }
                hl["@keyword.conditional"] = { fg = coral, bold = true }
                hl["@function"] = { fg = cyan }
                hl["@function.method"] = "@function"
                hl["@function.builtin"] = "@function"
                hl["@variable"] = { fg = text }
                hl["@module"] = "@variable"
                hl["@variable.parameter"] = { fg = "#fdd39f" }
                hl["@variable.member"] = { fg = muted }
                hl["@property"] = { fg = "#bbe3ee" }
                hl["@boolean"] = { fg = "#bbe3ee", bold = true }
                hl["@string"] = { fg = amber }
                hl["@constructor"] = { fg = muted }
                hl["@operator"] = { fg = muted }
                hl["@punctuation.bracket"] = { fg = muted }
                hl["@punctuation.delimiter"] = { fg = muted }
            end,
        })
        vim.cmd.colorscheme("solarized-osaka")
    end,
}
