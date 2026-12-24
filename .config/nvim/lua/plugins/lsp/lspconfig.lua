return {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
        "saghen/blink.cmp",
    },
    config = function()
        local capabilities = require("blink.cmp").get_lsp_capabilities()

        vim.api.nvim_create_autocmd("FileType", {
            pattern = "markdown",
            callback = function(event)
                local win = vim.fn.bufwinid(event.buf)
                if win == -1 or not vim.w[win].lsp_floating_bufnr then
                    return
                end
                vim.wo[win].concealcursor = "nvic"
                -- Only conceal Markdown headings, preserving comments in code examples.
                local parser = vim.treesitter.get_parser(event.buf, "markdown")
                if not parser then return end
                local root = parser:parse()[1]:root()
                local headings = vim.treesitter.query.parse("markdown", "(atx_heading (inline) @title)")
                for _, title in headings:iter_captures(root, event.buf) do
                    local row, col = title:start()
                    vim.fn.matchaddpos("Conceal", { { row + 1, 1, col } }, 10, -1, { window = win })
                end
            end,
        })

        local function buf_map(bufnr, mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, {
                buffer = bufnr,
                noremap = true,
                silent = true,
                desc = desc,
            })
        end

        vim.diagnostic.config({
            severity_sort = true,
            float = {
                title = " Diagnostics ",
                header = "",
                source = "if_many",
                max_width = 88,
                max_height = 16,
                suffix = "",
                format = function(diagnostic)
                    if diagnostic.code then
                        return ("[%s] %s"):format(diagnostic.code, diagnostic.message)
                    end
                    return diagnostic.message
                end,
                prefix = function(diagnostic)
                    local severity = vim.diagnostic.severity[diagnostic.severity]
                    return (" %-5s  "):format(severity), "DiagnosticLabel" .. severity
                end,
            },
            jump = {
                on_jump = function(diagnostic, bufnr)
                    if diagnostic then
                        vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
                    end
                end,
            },
        })

        local function on_attach(_, bufnr)
            buf_map(bufnr, "n", "K", function()
                vim.lsp.buf.hover({ title = " Documentation ", max_width = 88, max_height = 24 })
            end, "Show documentation")
            buf_map(bufnr, "n", "gD", vim.lsp.buf.declaration, "Go to declaration")
            buf_map(bufnr, "n", "gd", Snacks.picker.lsp_definitions, "Show LSP definitions")
            buf_map(bufnr, { "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code actions")
            buf_map(bufnr, "n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
            buf_map(bufnr, "n", "<leader>D", Snacks.picker.diagnostics_buffer, "Buffer diagnostics")
            buf_map(bufnr, "n", "<leader>d", vim.diagnostic.open_float, "Line diagnostics")
        end

        local function enable(name, config)
            vim.lsp.config(name, vim.tbl_deep_extend("force", {
                capabilities = capabilities,
                on_attach = on_attach,
            }, config or {}))
            vim.lsp.enable(name)
        end

        local function ansible_root(bufnr, on_dir)
            local fname = vim.api.nvim_buf_get_name(bufnr)
            local found = vim.fs.find({ "roles", "playbooks", ".git" }, {
                path = fname,
                upward = true,
            })

            if #found > 0 then
                on_dir(vim.fs.dirname(found[1]))
            end
        end

        enable("html", {
            filetypes = { "html", "templ", "vue" },
        })

        enable("cssls")
        enable("tailwindcss")

        enable("emmet_ls", {
            filetypes = {
                "html",
                "typescriptreact",
                "javascriptreact",
                "css",
                "sass",
                "scss",
                "less",
            },
        })

        local ts_ls_root = vim.lsp.config.ts_ls.root_dir
        local function typescript_root(native)
            return function(bufnr, on_dir)
                ts_ls_root(bufnr, function(root)
                    local tsc = root .. "/node_modules/.bin/tsc"
                    local use_native = false
                    if vim.bo[bufnr].filetype ~= "vue" and vim.fn.executable(tsc) == 1 then
                        local result = vim.system({ tsc, "--version" }, { text = true }):wait()
                        local version = vim.version.parse(result.stdout or "")
                        use_native = result.code == 0 and version ~= nil and version.major >= 7
                    end
                    if use_native == native then
                        on_dir(root)
                    end
                end)
            end
        end

        enable("tsc", {
            root_dir = typescript_root(true),
            cmd = function(dispatchers, config)
                return vim.lsp.rpc.start({ config.root_dir .. "/node_modules/.bin/tsc", "--lsp", "--stdio" }, dispatchers)
            end,
        })
        enable("ts_ls", {
            root_dir = typescript_root(false),
            init_options = {
                plugins = {
                    {
                        name = "@vue/typescript-plugin",
                        location = vim.fn.expand("$MASON/packages/vue-language-server")
                            .. "/node_modules/@vue/language-server",
                        languages = { "vue" },
                    },
                },
            },
            filetypes = {
                "typescript",
                "javascript",
                "javascriptreact",
                "typescriptreact",
                "vue",
            },
        })

        enable("vue_ls")
        enable("eslint")
        enable("ty")
        enable("clangd")

        enable("rust_analyzer", {
            settings = {
                ["rust-analyzer"] = {
                    checkOnSave = {
                        enable = true,
                        command = "clippy",
                    },
                },
            },
        })

        enable("bashls")
        enable("docker_compose_language_service")
        enable("dockerls")

        enable("ansiblels", {
            filetypes = { "yaml", "yml", "ansible" },
            root_dir = ansible_root,
        })

        enable("lua_ls", {
            settings = {
                Lua = {
                    diagnostics = {
                        globals = { "vim" },
                    },
                    workspace = {
                        library = {
                            [vim.fn.expand("$VIMRUNTIME/lua")] = true,
                            [vim.fn.stdpath("config") .. "/lua"] = true,
                        },
                    },
                    format = {
                        enable = true,
                    },
                },
            },
        })
    end,
}
