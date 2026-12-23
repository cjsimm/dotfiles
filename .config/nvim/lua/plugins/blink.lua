return {
    "saghen/blink.cmp",
    version = "1.*",
    dependencies = {
        {
            "L3MON4D3/LuaSnip",
            dependencies = { "rafamadriz/friendly-snippets", "cjsimm/custom-snippets" },
            config = function()
                require("luasnip").config.set_config({
                    region_check_events = "InsertEnter",
                    delete_check_events = "InsertLeave",
                })
                require("luasnip.loaders.from_vscode").lazy_load()
            end,
        },
    },
    opts = {
        cmdline = { enabled = false },
        signature = {
            enabled = true,
            window = { border = "rounded", show_documentation = false },
        },
        snippets = { preset = "luasnip" },
        sources = { providers = { lsp = { fallbacks = {} } } },
        completion = {
            list = { selection = { preselect = false, auto_insert = false } },
            accept = { auto_brackets = { enabled = false } },
            menu = { border = "rounded" },
            documentation = { auto_show = true, window = { border = "rounded" } },
        },
        keymap = {
            preset = "none",
            ["<C-k>"] = { "select_prev", "fallback" },
            ["<C-j>"] = { "select_next", "fallback" },
            ["<C-b>"] = { "scroll_documentation_up", "fallback" },
            ["<C-f>"] = { "scroll_documentation_down", "fallback" },
            ["<C-Space>"] = { "show", "fallback" },
            ["<C-e>"] = { "cancel", "fallback" },
            ["<CR>"] = { "accept", "fallback" },
            ["<Tab>"] = {
                function()
                    local ls = require("luasnip")
                    if ls.expand_or_locally_jumpable() then
                        vim.schedule(ls.expand_or_jump)
                        return true
                    end
                end,
                "fallback",
            },
            ["<S-Tab>"] = { "snippet_backward", "fallback" },
        },
    },
}
