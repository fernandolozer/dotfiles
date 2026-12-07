-- Desktop: workspaces 1-5 on DP-1, 6-10 on HDMI-A-1
for i = 1, 10 do
    hl.workspace_rule({ workspace = tostring(i), monitor = i <= 5 and "DP-1" or "HDMI-A-1", default = (i == 1 or i == 6) })
end

-- Startup apps, each on its own workspace without switching to it
hl.on("hyprland.start", function()
    hl.exec_cmd("firefox",                             { workspace = "1 silent" })
    hl.exec_cmd("kitty",                               { workspace = "1 silent" })
    hl.exec_cmd("google-chrome",                       { workspace = "6 silent" })
    hl.exec_cmd("flatpak run com.slack.Slack",         { workspace = "6 silent" })
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/rider", { workspace = "7 silent" }) -- ~/.local/bin isn't on Hyprland's PATH
end)
