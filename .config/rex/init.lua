rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind("alt+k", "client.tab.previous")
rex.bind("alt+up", "client.tab.previous")
rex.bind("alt+j", "client.tab.next")
rex.bind("alt+down", "client.tab.next")
rex.bind("ctrl+space>,", "client.tab.rename")
rex.action({
    name = "close_pane_or_tab",
    title = "Close Pane or Tab (Keep Session)",
    run = function(ctx)
        local view = assert(rex.session.view({ session_id = ctx.session_id }))
        for _, window in ipairs(view.windows or {}) do
            if window.window_id == view.active_window_id then
                if window.focused_block_id ~= ctx.block_id then return end
                local count = 0
                for _, layer in ipairs(window.layers or {}) do
                    count = count + #(layer.blocks or {})
                end
                if count > 1 then
                    rex.client.queue("pane.close")
                elseif count == 1 and #view.windows > 1 then
                    rex.client.queue("client.tab.close")
                end
                return
            end
        end
    end,
})
rex.bind("ctrl+space>x", "close_pane_or_tab")
rex.bind("ctrl+space>v", "pane.split", { direction = "right" })
rex.bind("ctrl+space>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })
rex.bind("ctrl+space>shift+-", "pane.split", { direction = "down" })

rex.action({
    name = "browse_files",
    title = "Browse Files",
    args = { home = "boolean?" },
    run = function(ctx, args)
        local directory = "~"
        if not args.home then
            local process = assert(rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id }))
            directory = (process.foreground and process.foreground.cwd) or (process.child and process.child.cwd)
            assert(directory, "Cannot determine this terminal's working directory")
        end
        assert(rex.session.new_split({
            session_id = ctx.session_id,
            anchor_id = ctx.block_id,
            direction = "horizontal",
            side = "after",
            layout = rex.layout.block({
                flavor = "com.superlogical.fs.browser",
                options = { working_dir = directory },
            }),
            focus = true,
        }))
    end,
})
rex.bind("ctrl+space>e", "browse_files")
rex.bind("ctrl+space>shift+e", "browse_files", { home = true })

rex.mode("resize", { exclusive = true })
rex.bind("ctrl+space>r", "client.mode.enter", { name = "resize" })
rex.bind("resize/enter", "client.mode.exit")

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    rex.bind("ctrl+space>shift+" .. key, "pane.move", { direction = direction })
    rex.bind("ctrl+space>shift+" .. direction, "pane.move", { direction = direction })
    rex.bind("resize/" .. key, "pane.resize", { direction = direction })
    rex.bind("resize/" .. direction, "pane.resize", { direction = direction })
    local function focus(ctx)
        local process = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
        local name = process and process.foreground and process.foreground.name
        if name == "nvim" or name == "nvimdiff" then
            return false -- Let Neovim try its own splits first.
        end
        assert(rex.session.focus_direction({ direction = direction, wrap = true }))
        return true
    end
    rex.bind("ctrl+" .. key, focus)
    rex.bind("ctrl+" .. direction, focus)
end
