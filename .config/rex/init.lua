-- Rex configuration, migrated from Herdr, Ghostty, WezTerm and iTerm2.

------------------------------------------------------------------------
-- Herdr (~/.config/herdr/config.toml), prefix ctrl+;
------------------------------------------------------------------------
rex.bind("ctrl+;>ctrl+;", "pane.send_key", { key = "ctrl+;" })

rex.bind("ctrl+;>shift+s", "client.settings")
rex.bind("ctrl+;>s", "session.switch")
rex.bind("ctrl+;>w", "session.switch")
rex.bind("ctrl+;>r", "client.config.reload")
rex.bind("ctrl+;>shift+9", "session.previous")
rex.bind("ctrl+;>shift+0", "session.next")
rex.bind("ctrl+;>,", "client.tab.rename")
rex.bind("ctrl+;>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+;>enter", "pane.split", { direction = "down" })
rex.bind("ctrl+;>m", "pane.zoom")
rex.bind("ctrl+;>shift+r", "client.mode.enter", { name = "resize" })

-- Herdr's resize mode
rex.mode("resize", { exclusive = true })
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })

------------------------------------------------------------------------
-- WezTerm (~/.config/wezterm/wezterm.lua), leader ctrl+s
------------------------------------------------------------------------
rex.bind("ctrl+s>ctrl+s", "pane.send_key", { key = "ctrl+s" })

rex.bind("ctrl+s>v", "pane.split", { direction = "right" })
rex.bind("ctrl+s>h", "pane.split", { direction = "down" })
rex.bind("ctrl+s>c", "client.tab.new")
rex.bind("ctrl+s>q", "pane.close")
rex.bind("ctrl+s>left", "pane.focus", { direction = "left" })
rex.bind("ctrl+s>right", "pane.focus", { direction = "right" })
rex.bind("ctrl+s>down", "pane.focus", { direction = "down" })
rex.bind("ctrl+s>up", "pane.focus", { direction = "up" })
rex.bind("ctrl+s>z", "pane.zoom")
for i = 1, 5 do
  rex.bind("ctrl+s>" .. i, "client.tab.goto", { index = i })
end
