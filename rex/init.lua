-- Migrated from tmux (~/.dotfiles/.tmux.conf), prefix ctrl+a
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>a", "client.config.reload")
rex.bind("ctrl+a>h", "pane.focus_previous")
rex.bind("ctrl+a>j", "client.tab.previous")
rex.bind("ctrl+a>k", "client.tab.next")
rex.bind("ctrl+a>l", "pane.focus_next")
