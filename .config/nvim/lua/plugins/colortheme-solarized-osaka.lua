return {
    "craftzdog/solarized-osaka.nvim",
    lazy = false,
    priority = 1100,
    config = function()
        require("solarized-osaka").setup({
            transparent = true,
            on_highlights = function(hl)
                local c = require("config.seashells")

                hl.LineNr = { fg = c.line_number }
                hl.CursorLineNr = { fg = c.amber, bold = true }
                hl.EndOfBuffer = { fg = c.raised }
                hl.Comment = { fg = c.comment, italic = true }
                hl.SnacksIndent = { fg = c.raised, nocombine = true }
                hl.SnacksIndentScope = { fg = c.scope, nocombine = true }
                hl.WinSeparator = { fg = c.divider }
                hl.Visual = { bg = c.selected }
                hl.MatchParen = { fg = c.cyan, bg = c.selected, bold = true }
                hl.Search = { fg = c.bright, bg = c.selected }
                hl.IncSearch = { fg = c.canvas, bg = c.amber }
                hl.LspReferenceText = { bg = c.raised }
                hl.LspReferenceRead = "LspReferenceText"
                hl.LspReferenceWrite = { bg = c.selected }
                hl.Directory = { fg = c.cyan }
                hl.OilDir = "Directory"
                hl.OilDirIcon = "Directory"

                hl.NormalFloat = { fg = c.text, bg = c.panel }
                hl.FloatBorder = { fg = c.border, bg = c.panel }
                hl.FloatTitle = { fg = c.cyan, bg = c.panel, bold = true }
                hl.Pmenu = "NormalFloat"
                hl.PmenuSel = { fg = c.bright, bg = c.selected }
                hl.PmenuMatch = { fg = c.amber, bold = true }
                hl.PmenuSbar = { bg = c.panel }
                hl.PmenuThumb = { bg = c.border }

                hl.WhichKey = { fg = c.cyan, bold = true }
                hl.WhichKeyGroup = { fg = c.amber }
                hl.WhichKeyDesc = { fg = c.text }
                hl.WhichKeySeparator = { fg = c.muted }
                hl.WhichKeyBorder = "FloatBorder"
                hl.WhichKeyValue = { fg = c.sand }
                hl.TreesitterContext = { bg = c.chrome }
                hl.TreesitterContextLineNumber = { fg = c.muted, bg = c.chrome }

                hl.BlinkCmpMenu = "Pmenu"
                hl.BlinkCmpMenuBorder = "FloatBorder"
                hl.BlinkCmpLabel = { fg = c.text }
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
                hl.SnacksPickerPrompt = { fg = c.cyan, bold = true }
                hl.SnacksPickerToggle = { fg = c.muted, bg = c.panel }
                hl.SnacksPickerMatch = "PmenuMatch"
                hl.SnacksPickerDir = { fg = c.muted }
                hl.SnacksPickerTotals = "SnacksPickerDir"
                hl.SnacksPickerFile = { fg = c.sand }
                hl.SnacksInputNormal = "NormalFloat"
                hl.SnacksInputBorder = "FloatBorder"

                hl.NoiceCmdlineIcon = { fg = c.cyan }
                hl.NoiceCmdlinePopup = "NormalFloat"
                hl.NoiceCmdlinePopupBorder = "FloatBorder"
                hl.NoiceCmdlinePopupTitleCmdline = "FloatTitle"
                hl.NoicePopupmenuMatch = "PmenuMatch"

                local severity = { Error = c.coral, Warn = c.amber, Info = c.cyan, Hint = c.muted }
                for level, color in pairs(severity) do
                    hl["Diagnostic" .. level] = { fg = color }
                    hl["DiagnosticVirtualText" .. level] = { fg = color, bg = c.panel }
                    hl["DiagnosticUnderline" .. level] = { undercurl = true, sp = color }
                    hl["DiagnosticLabel" .. level:upper()] = { fg = color, bold = true }
                    hl["DiagnosticFloating" .. level] = "NormalFloat"
                    hl["SnacksNotifier" .. level] = "NormalFloat"
                    hl["SnacksNotifierBorder" .. level] = "FloatBorder"
                    hl["SnacksNotifierIcon" .. level] = { fg = color }
                    hl["SnacksNotifierTitle" .. level] = "DiagnosticLabel" .. level:upper()
                end

                hl["@keyword"] = { fg = c.coral, italic = true }
                hl["@keyword.function"] = { fg = c.coral, bold = true }
                hl["@keyword.conditional"] = { fg = c.coral, bold = true }
                hl["@keyword.import"] = "@keyword"
                hl["@keyword.repeat"] = "@keyword"
                hl["@keyword.javascript"] = "@keyword"
                hl["@keyword.return.javascript"] = "@keyword.return"
                hl["@keyword.tsx"] = "@keyword"
                hl["@keyword.return.tsx"] = "@keyword.return"
                hl["@function"] = { fg = c.cyan }
                hl["@function.method"] = "@function"
                hl["@function.builtin"] = "@function"
                hl["@variable"] = { fg = c.text }
                hl["@module"] = "@variable"
                hl["@variable.javascript"] = "@variable"
                hl["@variable.typescript"] = "@variable"
                hl["@variable.parameter"] = { fg = c.peach }
                hl["@variable.member"] = { fg = c.muted }
                hl["@property"] = { fg = c.bright }
                hl["@boolean"] = { fg = c.bright, bold = true }
                hl["@string"] = { fg = c.amber }
                hl["@constructor"] = { fg = c.muted }
                hl["@operator"] = { fg = c.muted }
                hl["@punctuation.bracket"] = { fg = c.muted }
                hl["@punctuation.delimiter"] = { fg = c.muted }
            end,
        })
        vim.cmd.colorscheme("solarized-osaka")
    end,
}
