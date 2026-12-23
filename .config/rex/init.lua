rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind("alt+shift+h", "client.tab.previous")
rex.bind("alt+shift+l", "client.tab.next")
rex.bind("ctrl+space>,", "client.tab.rename")
rex.bind("ctrl+space>x", "pane.close")
rex.bind("ctrl+space>v", "pane.split", { direction = "right" })
rex.bind("ctrl+space>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })
rex.bind("ctrl+space>shift+-", "pane.split", { direction = "down" })

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    rex.bind("ctrl+" .. key, function(ctx)
        local process = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
        local name = process and process.foreground and process.foreground.name
        if name == "nvim" or name == "nvimdiff" then
            return false -- Let Neovim try its own splits first.
        end
        assert(rex.session.focus_direction({ direction = direction, wrap = true }))
        return true
    end)
end
