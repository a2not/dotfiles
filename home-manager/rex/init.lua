-- cmd+shift+n opens the host picker, then creates the session there
rex.bind("cmd+n", "session.new.on_host")

-- The old ghostty next/prev tab pair now moves between sessions
rex.bind("cmd+shift+]", "session.next")
rex.bind("cmd+shift+[", "session.previous")

-- bindings from my tmux config
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>[", "pane.copy_mode.enter")
rex.bind("shift+right", "client.tab.next")
rex.bind("shift+left", "client.tab.previous")
rex.bind("option+right", "pane.focus.right")
rex.bind("option+left", "pane.focus.left")
rex.bind("option+up", "pane.focus.up")
rex.bind("option+down", "pane.focus.down")
