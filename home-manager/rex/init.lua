-- cmd+shift+n opens the host picker, then creates the session there
rex.bind("cmd+shift+n", "session.new.on_host")

-- The old ghostty next/prev tab pair now moves between sessions
rex.bind("cmd+shift+]", "session.next")
rex.bind("cmd+shift+[", "session.previous")

-- bindings from my tmux config
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>[", "pane.copy_mode.enter")
rex.bind("shift+right", "client.tab.next")
rex.bind("shift+left", "client.tab.previous")
