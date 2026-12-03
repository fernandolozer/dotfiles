-- Desktop: workspaces 1-5 on DP-1, 6-10 on HDMI-A-1
for i = 1, 10 do
    hl.workspace_rule({ workspace = tostring(i), monitor = i <= 5 and "DP-1" or "HDMI-A-1", default = (i == 1 or i == 6) })
end
