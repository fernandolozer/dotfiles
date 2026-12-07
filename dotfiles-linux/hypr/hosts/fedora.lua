-- Laptop: built-in panel; external monitors fall back to the preferred/auto default.
hl.monitor({ output = "eDP-1", mode = "1920x1200@60", position = "0x0", scale = 1 })

-- Startup apps
hl.on("hyprland.start", function()
    hl.exec_cmd("flatpak run com.slack.Slack")
    hl.exec_cmd("google-chrome")
    hl.exec_cmd("firefox")
    hl.exec_cmd("kitty")
end)
