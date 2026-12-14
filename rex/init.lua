-- Migrated from tmux (~/.dotfiles/.tmux.conf), prefix ctrl+a
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>a", "client.config.reload")
rex.bind("ctrl+a>h", "pane.focus_previous")
rex.bind("ctrl+a>j", "client.tab.previous")
rex.bind("ctrl+a>k", "client.tab.next")
rex.bind("ctrl+a>l", "pane.focus_next")
rex.bind("ctrl+a>c", "client.tab.new")

rex.action({
	name = "opencode_tab",
	title = "Open opencode in New Tab",
	run = function(ctx, args)
		local options = { command = { "opencode" } }
		local res = rex.block.call("com.superlogical.terminal", "pwd", {})
		local path = res and res.pwd and res.pwd:match("^file://[^/]*(/.*)$")
		if path then
			options.cwd = path:gsub("%%(%x%x)", function(h)
				return string.char(tonumber(h, 16))
			end)
		end
		local w, err = rex.session.new_window({
			focus = true,
			layout = rex.layout.block({
				flavor = "com.superlogical.terminal.shell",
				options = options,
			}),
		})
		if err ~= nil then
			error(err, 0)
		end
		rex.exec({ "sleep", "0.1" })
		rex.client.queue("client.tab.goto", { index = -1 })
		return { window_id = w.window_id }
	end,
})
rex.bind("ctrl+a>o", "opencode_tab")
