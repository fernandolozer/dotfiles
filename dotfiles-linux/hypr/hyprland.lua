-- Hyprland 0.57 config, Omarchy-style (Kanagawa colours, flat look, Waybar on top).
-- Original default config backed up as hyprland.lua.bak-default.
-- Press SUPER + K to see every shortcut.

---------------- MONITORS ----------------
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

local function load_if_exists(path)
    local f = io.open(path)
    if f then f:close(); dofile(path) end
end

-- Per-machine settings (monitors, workspace rules...) in hypr/hosts/<hostname>.lua.
local p = io.popen("uname -n")
local host = (p and p:read("*l") or ""):lower()  -- hostnames like "Computador" vs hosts/computador.lua
if p then p:close() end
load_if_exists(os.getenv("HOME") .. "/.config/hypr/hosts/" .. host .. ".lua")
-- Layout saved by nwg-displays (per machine, not in the repo) overrides everything above.
load_if_exists(os.getenv("HOME") .. "/.config/hypr/monitors.lua")

---------------- PROGRAMS ----------------
local terminal    = "kitty"
local fileManager = "dolphin"
local browser     = "google-chrome"
local menu        = "fuzzel"
local scripts     = os.getenv("HOME") .. "/.config/hypr/scripts"

-- Theme colours from hypr/scripts/theme.sh (SUPER+SHIFT+Y); Kanagawa if none was applied yet.
local theme = { bg = "1f1f28", bg_alt = "2a2a37", fg = "dcd7ba", blue = "7e9cd8", accent = "e6c384" }
local ok, t = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/theme/colors.lua")
-- Merge over the defaults, so a colors.lua written by an older theme.sh can't leave a field nil.
if ok and type(t) == "table" then for k, v in pairs(t) do theme[k] = v end end

---------------- AUTOSTART ----------------
hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/libexec/pam_kwallet_init")           -- unlock the KDE wallet opened at login (Plasma does this itself), else apps fall back to a locked gnome-keyring and prompt
    hl.exec_cmd(scripts .. "/theme.sh --apply")            -- current theme: GTK dark/light for Chrome/Slack, app colours
    hl.exec_cmd("hyprpm reload -n")                        -- plugins enabled with hyprpm (Hyprspace overview)
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("wl-paste --watch cliphist store")
    hl.exec_cmd("hyprpaper")                               -- wallpaper (hypr/hyprpaper.conf)
    hl.exec_cmd("hyprsunset")                              -- night light (hypr/hyprsunset.conf)
    hl.exec_cmd("swayosd-server")                          -- volume/brightness popups
    hl.exec_cmd("udiskie --automount --notify --smart-tray") -- auto-mount USB drives, tray icon to eject
end)
-- Everyday apps (Slack, browsers, terminal) start from hosts/<hostname>.lua, so each machine picks their workspaces.

---------------- ENVIRONMENT ----------------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("HYPRCURSOR_THEME", "Adwaita")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

---------------- LOOK AND FEEL ----------------
hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 5,
        border_size = 3,
        col = {
            active_border   = "rgba(" .. theme.accent .. "ff)",
            inactive_border = "rgba(" .. theme.bg_alt .. "88)", -- near-background, so the active one pops
        },
        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },
    decoration = {
        rounding         = 0,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        shadow = { enabled = true, range = 4, render_power = 3, color = tonumber("ee" .. theme.bg, 16) },
        blur   = { enabled = true, size = 3, passes = 2, vibrancy = 0.1696 },
    },
    group = {
        col = {
            border_active   = "rgba(" .. theme.accent .. "ff)",
            border_inactive = "rgba(" .. theme.bg_alt .. "88)",
        },
        groupbar = {
            text_color = "rgba(" .. theme.fg .. "ff)",
            col = {
                active   = "rgba(" .. theme.accent .. "ff)",
                inactive = "rgba(" .. theme.bg_alt .. "ff)",
            },
        },
    },
    animations = { enabled = true },
    dwindle    = { preserve_split = true },
    master     = { new_status = "master" },
    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = tonumber("ff" .. theme.bg, 16), -- shown until hyprpaper draws the wallpaper
        focus_on_activate        = true,
    },
    binds  = { workspace_back_and_forth = true },
    layers = { allow_new_top_layers_over_existing_fullscreen = true },
    cursor = { no_hardware_cursors = true },
    input = {
        kb_layout    = "us",
        kb_variant   = "intl",
        follow_mouse = 1,
        sensitivity  = 0,
        repeat_rate  = 40,
        repeat_delay = 250,
        natural_scroll = true,
        touchpad = { natural_scroll = true },
    },
})

-- Hyprspace workspace overview (plugin, see hyprland.sh); only once hyprpm has loaded it.
if hl.plugin.overview then
    hl.config({
        plugin = {
            overview = {
                panelColor                = "#" .. theme.bg,
                panelBorderColor          = "#" .. theme.accent,
                workspaceActiveBorder     = "#" .. theme.accent,
                autoDrag                  = true,
            },
        },
    })
end

hl.curve("easeOutQuint", { type = "bezier", points = { {0.23, 1},  {0.32, 1} } })
hl.curve("linear",       { type = "bezier", points = { {0, 0},     {1, 1} } })
hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5}, {0.75, 1} } })
hl.curve("quick",        { type = "bezier", points = { {0.15, 0},  {0.1, 1} } })
hl.curve("easy",         { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",     enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",     enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",    enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 4.1,  spring = "easy",   style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fade",       enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",     enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "slide" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

---------------- KEYBINDINGS ----------------
local M = "SUPER"
local run = hl.dsp.exec_cmd
local function bind(keys, dsp, desc, opts)
    opts = opts or {}
    opts.description = desc
    hl.bind(keys, dsp, opts)
end

-- Apps
bind(M .. " + RETURN",    run(terminal),    "Terminal")
bind(M .. " + SPACE",     run(menu),        "App launcher")
bind(M .. " + B",         run(browser),     "Browser")
bind(M .. " + E",         run(fileManager), "File manager")
bind(M .. " + SHIFT + C", run("hyprpicker -a -n"), "Colour picker (copies hex)")
bind(M .. " + SHIFT + W", run(scripts .. "/wallpaper.sh"), "Wallpaper picker")
bind(M .. " + SHIFT + Y", run(scripts .. "/theme.sh"), "Theme picker")
bind(M .. " + K",         run(scripts .. "/keybinds.sh"), "Show shortcuts")
bind("ALT + TAB",         run(scripts .. "/window-switcher.sh"), "Switch to any window (jumps to its workspace)")
bind(M .. " + CTRL + V",  run(scripts .. "/clipboard.sh"), "Clipboard history (with image thumbnails)")
bind("CTRL + SHIFT + V",  run(scripts .. "/clipboard.sh"), "Clipboard history (same as SUPER + CTRL + V)")
bind(M .. " + SHIFT + T", run(terminal .. " -e btop"), "System monitor (btop)")
bind(M .. " + C",         run(scripts .. "/calc.sh"), "Calculator (Enter on empty line copies the result)")
bind(M .. " + PERIOD",    run(scripts .. "/emoji.sh"), "Emoji picker")
bind(M .. " + N",         run(scripts .. "/notifications.sh"), "Notification history (copies the text)")
bind(M .. " + SHIFT + N", run("makoctl restore"), "Show the last dismissed notification again")
bind(M .. " + CTRL + N",  run("makoctl invoke"), "Open the newest notification in its app (like clicking it)")
bind(M .. " + ALT + N",   run("makoctl dismiss -a"), "Dismiss all notifications on screen")

-- Session
bind(M .. " + ESCAPE",    run(scripts .. "/power-menu.sh"), "Power menu")
bind(M .. " + CTRL + L",  run("loginctl lock-session"),     "Lock screen")
bind(M .. " + SHIFT + R", hl.dsp.reload_config(),           "Reload Hyprland config")
bind(M .. " + SHIFT + B", run("pkill waybar; waybar"),      "Restart Waybar")

-- Windows
bind(M .. " + W", hl.dsp.window.close(),                           "Close window")
bind(M .. " + F", hl.dsp.window.fullscreen(),                      "Fullscreen")
bind(M .. " + M", hl.dsp.window.fullscreen({ mode = "maximized" }), "Maximize (keep bar/gaps)")
bind(M .. " + T", hl.dsp.window.float({ action = "toggle" }),      "Toggle floating")
bind(M .. " + J", hl.dsp.layout("togglesplit"),                    "Toggle split direction")
bind(M .. " + P", hl.dsp.window.pseudo(),                          "Pseudo-tile")
bind(M .. " + O", hl.dsp.window.pin(),                             "Pin floating window")
bind(M .. " + A", function() if hl.plugin.overview then hl.plugin.overview.toggle("all") end end, "Workspace overview (Hyprspace)")
bind(M .. " + G", hl.dsp.group.toggle(),                           "Toggle window group (tabs)")

for key, dir in pairs({ left = "left", right = "right", up = "up", down = "down", h = "left", l = "right" }) do
    bind(M .. " + " .. key,         hl.dsp.focus({ direction = dir }),       "Focus " .. dir)
    bind(M .. " + SHIFT + " .. key, hl.dsp.window.swap({ direction = dir }), "Swap window " .. dir)
end

bind(M .. " + MINUS",         hl.dsp.window.resize({ x = -60, y = 0,   relative = true }), "Shrink width",  { repeating = true })
bind(M .. " + EQUAL",         hl.dsp.window.resize({ x = 60,  y = 0,   relative = true }), "Grow width",    { repeating = true })
bind(M .. " + SHIFT + MINUS", hl.dsp.window.resize({ x = 0,   y = -60, relative = true }), "Shrink height", { repeating = true })
bind(M .. " + SHIFT + EQUAL", hl.dsp.window.resize({ x = 0,   y = 60,  relative = true }), "Grow height",   { repeating = true })

hl.bind(M .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, description = "Drag window" })
hl.bind(M .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

-- Workspaces
for i = 1, 10 do
    local key = i % 10
    bind(M .. " + " .. key,         hl.dsp.focus({ workspace = i }),       "Go to workspace " .. i)
    bind(M .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), "Move window to workspace " .. i)
end
bind(M .. " + TAB",         hl.dsp.focus({ workspace = "e+1" }),                   "Next workspace")
bind(M .. " + SHIFT + TAB", hl.dsp.focus({ workspace = "e-1" }),                   "Previous workspace")
bind(M .. " + S",           hl.dsp.workspace.toggle_special("scratch"),            "Toggle scratchpad")
bind(M .. " + SHIFT + S",   hl.dsp.window.move({ workspace = "special:scratch" }), "Send window to scratchpad")
hl.bind(M .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(M .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Screenshots. PRINT / SHIFT+PRINT open Satty to annotate: Enter copies, Ctrl+S saves to ~/Pictures/Screenshots.
local satty = "satty --filename - --early-exit --copy-command wl-copy"
    .. " --actions-on-enter save-to-clipboard --output-filename ~/Pictures/Screenshots/%F_%H-%M-%S.png"
bind("PRINT",         run("mkdir -p ~/Pictures/Screenshots; g=$(slurp) && grim -g \"$g\" - | " .. satty), "Screenshot region (edit in Satty)")
bind("SHIFT + PRINT", run("mkdir -p ~/Pictures/Screenshots; grim - | " .. satty), "Screenshot full screen (edit in Satty)")
-- Quick region shot without the editor: saved and copied straight away.
local shot = "mkdir -p ~/Pictures/Screenshots && f=~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png && "
bind("CTRL + PRINT",  run(shot .. "g=$(slurp) && grim -g \"$g\" \"$f\" && wl-copy < \"$f\" && notify-send Screenshot \"$f\""), "Quick screenshot region (no editor)")
bind(M .. " + PRINT",   run("kooha"), "Screen recorder (Kooha)")
bind(M .. " + SHIFT + PRINT", run(scripts .. "/ocr.sh"), "Copy text from a screen region (OCR)")

-- Media / hardware keys
local L = { locked = true, repeating = true }
-- SwayOSD changes the value and shows a popup; volume is capped at 100%.
local osd = "swayosd-client --max-volume 100 "
bind("XF86AudioRaiseVolume",  run(osd .. "--output-volume +5"),          "Volume up",       L)
bind("XF86AudioLowerVolume",  run(osd .. "--output-volume -5"),          "Volume down",     L)
bind("XF86AudioMute",         run(osd .. "--output-volume mute-toggle"), "Mute",            { locked = true })
bind("XF86AudioMicMute",      run(osd .. "--input-volume mute-toggle"),  "Mute mic",        { locked = true })
bind("XF86MonBrightnessUp",   run(osd .. "--brightness +5"),             "Brightness up",   L)
bind("XF86MonBrightnessDown", run(osd .. "--brightness -5"),             "Brightness down", L)
bind("XF86AudioNext",  run("playerctl next"),       "Next track",     { locked = true })
bind("XF86AudioPrev",  run("playerctl previous"),   "Previous track", { locked = true })
bind("XF86AudioPlay",  run("playerctl play-pause"), "Play/pause",     { locked = true })
bind("XF86AudioPause", run("playerctl play-pause"), "Play/pause",     { locked = true })

---------------- RULES ----------------
hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
hl.window_rule({
    name  = "float-utilities",
    match = { class = "^(org.pulseaudio.pavucontrol|blueman-manager|nm-connection-editor|org.gnome.Calculator)$" },
    float = true, size = "900 600", center = true,
})
hl.window_rule({ name = "float-satty", match = { class = "^(com.gabm.satty)$" }, float = true, size = "2000 1200", center = true })
hl.window_rule({ name = "float-worldclock", match = { class = "^(worldclock)$" }, float = true, size = "640 360", center = true })
hl.window_rule({ name = "tile-chrome-meet", match = { class = "^(google-chrome)$", title = "^Meet" }, tile = true })
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
hl.window_rule({ name = "solo-no-border",       match = { float = false, workspace = "w[tv1]" }, border_size = 0 })
hl.window_rule({ name = "solo-max-no-border",   match = { float = false, workspace = "f[1]" },   border_size = 0 })
hl.layer_rule({ name = "blur-waybar",  match = { namespace = "waybar" },   blur = true })
hl.layer_rule({ name = "blur-launcher", match = { namespace = "launcher" }, blur = true })
hl.layer_rule({ name = "blur-rofi",     match = { namespace = "rofi" },     blur = true })
