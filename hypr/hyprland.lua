-- Lua port of hyprland.conf (Hyprland 0.57+). API stubs: /usr/share/hypr/stubs/hl.meta.lua
-- See https://wiki.hypr.land/configuring/

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 2, bitdepth = 8 })

local theme = require("themes.material-rose-pine-dark")

local terminal    = "ghostty"
local fileManager = "thunar"
local menu        = "rofi -show drun -config ~/.config/rofi/themes/spotlight.rasi"
local browser     = "zen-browser"
local wallpaper   = "awww-daemon"
local netflix     = "firefox -P ffplay --name ffplay https://netflix.com"
local chatgpt     = "firefox -P chat --name ffleft --new-window https://chat.openai.com"
local whatsapp    = "firefox -P chat --name ffleft --new-window https://web.whatsapp.com"
local togglebar   = 'if pgrep -x "waybar" >/dev/null; then killall waybar; else waybar & fi'
local cmds        = "~/.config/hypr/scripts/cmd-launcher"
local cliphist    = "cliphist list | wofi --dmenu | cliphist decode | wl-copy"
-- `hyprctl keyword` is gone in Lua mode; hyprctl eval runs Lua instead.
local screenshotarea = [[hyprctl eval 'hl.animation({ leaf = "fadeOut", enabled = false })'; ]]
    .. [[grimblast --notify copysave area; ]]
    .. [[hyprctl eval 'hl.animation({ leaf = "fadeOut", enabled = true, speed = 4, bezier = "default" })']]

-- Execute your favorite apps at launch (exec-once)
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("pactl load-module module-switch-on-connect")
    hl.exec_cmd("waybar")
    hl.exec_cmd("udiskie")
    -- hl.exec_cmd("wluma")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")  -- Stores only text data
    hl.exec_cmd("wl-paste --type image --watch cliphist store") -- Stores only image data
    hl.exec_cmd(wallpaper)
    hl.exec_cmd("~/dotfiles/bin/startpage.sh >~/.local/cache/minwall/server.log 2>&1")
    hl.exec_cmd(browser,  { workspace = "3 silent" })
    hl.exec_cmd(terminal, { workspace = "2 silent" })
    hl.exec_cmd(whatsapp, { workspace = "1 silent" })
    hl.exec_cmd(chatgpt,  { workspace = "1 silent" })
    hl.dispatch(hl.dsp.focus({ workspace = 1 }))
    hl.dispatch(hl.dsp.focus({ workspace = 3 }))
    hl.dispatch(hl.dsp.focus({ workspace = 2 }))
end)

-- Some default env vars.
hl.env("XCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct") -- change to qt6ct if you have that

-- For all categories, see https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in          = 2,
        gaps_out         = 2,
        border_size      = 0,
        col = {
            inactive_border = theme.muted,
            active_border   = { colors = { theme.iris, theme.rose, theme.pine }, angle = 60 },
        },
        layout           = "dwindle",
        resize_on_border = true,
        allow_tearing    = false,
    },

    decoration = {
        rounding           = 6,
        active_opacity     = 1.0,
        inactive_opacity   = 0.95,
        fullscreen_opacity = 1.0,

        dim_inactive = false,

        shadow = {
            enabled      = false, -- Gaming optimization
            offset       = { 2, 2 },
            range        = 4,
            render_power = 2,
            color        = "rgba(00000066)",
        },

        blur = {
            enabled           = true, -- Gaming optimization
            size              = 10,
            passes            = 3,
            new_optimizations = true,
            ignore_opacity    = true,

            -- The "Frost" effect settings:
            noise      = 0.05, -- Adds a subtle grain, mimicking physical frosted glass
            contrast   = 0.9,  -- Slightly lowers contrast behind the glass
            brightness = 0.8,  -- Slightly darkens what's behind it for readability
            vibrancy   = 0.2,  -- Keeps colors popping just a little bit
        },
    },

    input = {
        kb_layout    = "us",
        kb_variant   = "",
        kb_model     = "",
        kb_options   = "ctrl:nocaps",
        kb_rules     = "",
        follow_mouse = 0,
        touchpad = {
            natural_scroll = true,
            scroll_factor  = 0.2,
        },
        sensitivity   = -0.1, -- -1.0 - 1.0, 0 means no modification.
        accel_profile = "flat",
    },

    animations = { enabled = true },

    dwindle = {
        -- pseudotile = true, -- master switch for pseudotiling
        preserve_split = true, -- you probably want this
    },

    xwayland = { force_zero_scaling = true },

    group = {
        col = {
            border_active   = "rgba(ffffff00)",
            border_inactive = "rgba(ffffff00)",
        },
        groupbar = {
            enabled   = false,
            height    = 1, -- font_size = 0 dropped: 0.57 rejects < 2, and the bar is disabled anyway
            scrolling = false,
            col = {
                active   = "rgba(26233aff)",
                inactive = "rgba(191724ff)",
            },
        },
    },

    misc = {
        force_default_wallpaper = -1, -- Set to 0 or 1 to disable the anime mascot wallpapers
        focus_on_activate       = true,
        disable_hyprland_logo   = true,
        middle_click_paste      = false,
        -- vfr = true, -- Gaming optimization
    },
})

-- See https://wiki.hypr.land/configuring/core/animations/
hl.curve("overshot",  { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
hl.curve("smoothOut", { type = "bezier", points = { {0.36, 0},   {0.66, -0.56} } })
hl.curve("smoothIn",  { type = "bezier", points = { {0.25, 1},   {0.5, 1} } })

hl.animation({ leaf = "windows",     enabled = true, speed = 1.5, bezier = "overshot",  style = "slide" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 1.5, bezier = "smoothOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 1.5, bezier = "default" })
hl.animation({ leaf = "border",      enabled = true, speed = 10,  bezier = "default" })
hl.animation({ leaf = "fade",        enabled = true, speed = 10,  bezier = "smoothIn" })
hl.animation({ leaf = "fadeDim",     enabled = true, speed = 10,  bezier = "smoothIn" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 0.1, bezier = "default" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- See https://wiki.hypr.land/configuring/core/rules/
hl.window_rule({ match = { class = "ffleft" }, workspace = "1", rounding = 12, group = "set" })

hl.window_rule({ match = { class = "alacritty" },             workspace = "2" })
hl.window_rule({ match = { class = "com.mitchellh.ghostty" }, workspace = "2" })
hl.window_rule({ match = { class = "kitty" },                 workspace = "2" })

hl.window_rule({ match = { class = "zen" }, workspace = "3" })

hl.window_rule({ match = { class = "ffplay" }, workspace = "4", rounding = 0 })

hl.window_rule({ match = { class = "com.mitchellh.ghostty" }, rounding = 0, fullscreen = true })
hl.window_rule({ match = { class = "(cs2)" }, fullscreen = true, immediate = true, content = "game" })
hl.window_rule({ match = { title = "^(file_progress|confirm|dialog|download|notification|error|splash|confirmreset)$" }, float = true })
hl.window_rule({ match = { title = "^(Lxappearance|pavucontrol-qt|pavucontrol|file-roller|branchdialog)$" }, float = true })
hl.window_rule({ match = { title = "^(Media viewer|Save Image|Volume Control|Picture-in-Picture)$" }, float = true })
hl.window_rule({ match = { title = "^(wifi|bluetooth)$" }, float = true })
hl.window_rule({ match = { title = ".*(File|Open).*" }, float = true })
hl.window_rule({ match = { title = "^(Volume Control)$" }, size = { 800, 600 } })

hl.workspace_rule({ workspace = "1", default_name = "everything", default = false, persistent = true, monitor = "eDP-1" })
hl.workspace_rule({ workspace = "2", default_name = "code",       default = true,  persistent = true, monitor = "eDP-1" })
hl.workspace_rule({ workspace = "3", default_name = "browser",    default = false, persistent = true, monitor = "eDP-1" })
hl.workspace_rule({ workspace = "4", default_name = "play",       default = false, persistent = true, monitor = "eDP-1",
    gaps_in = 0, gaps_out = 0, no_border = true })

hl.layer_rule({ match = { namespace = "waybar" }, blur = true })
hl.layer_rule({ match = { namespace = "rofi" },   blur = true, ignore_alpha = 0.3 })
-- hl.layer_rule({ match = { namespace = "notifications" }, blur = true })

-- See https://wiki.hypr.land/configuring/core/binds/
hl.bind("SUPER + C",                   hl.dsp.window.close())
hl.bind("SUPER + CONTROL + SHIFT + Q", hl.dsp.exit())
hl.bind("SUPER + RETURN",              hl.dsp.exec_cmd(terminal))
hl.bind("SUPER + E",                   hl.dsp.exec_cmd(fileManager))
hl.bind("SUPER + B",                   hl.dsp.exec_cmd(browser))
hl.bind("SUPER + F",                   hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + R",                   hl.dsp.exec_cmd(menu))
-- hl.bind("SUPER + J", hl.dsp.layout("togglesplit"))
hl.bind("SUPER + N",                   hl.dsp.exec_cmd(netflix))
hl.bind("SUPER + W",                   hl.dsp.exec_cmd(whatsapp))
hl.bind("SUPER + G",                   hl.dsp.exec_cmd(chatgpt))
hl.bind("SUPER + V",                   hl.dsp.exec_cmd(cliphist))
hl.bind("CONTROL + SHIFT + S",         hl.dsp.exec_cmd("~/dotfiles/bin/powermenu"))
hl.bind("SUPER + SHIFT + B",           hl.dsp.exec_cmd(togglebar))
hl.bind("ALT + SPACE",                 hl.dsp.exec_cmd(cmds))

-- Cycle windows, or tabs inside a group (was cyclenext.sh, whose hyprctl syntax Lua mode rejects)
local function cycle(forward)
    return function()
        local win = hl.get_active_window()
        if win and win.group then
            hl.dispatch(forward and hl.dsp.group.next() or hl.dsp.group.prev())
        else
            hl.dispatch(hl.dsp.window.cycle_next({ next = forward }))
        end
    end
end
hl.bind("SUPER + SHIFT + J", cycle(true))
hl.bind("SUPER + SHIFT + K", cycle(false))
hl.bind("SUPER + SHIFT + G", hl.dsp.group.toggle())

-- Switch workspaces
hl.bind("ALT + SHIFT + J", hl.dsp.focus({ workspace = "r-1" }))
hl.bind("ALT + SHIFT + K", hl.dsp.focus({ workspace = "r+1" }))
-- Move active window to a workspace
hl.bind("ALT + SHIFT + P", hl.dsp.window.move({ workspace = "r-1" }))
hl.bind("ALT + SHIFT + N", hl.dsp.window.move({ workspace = "r+1" }))
for i = 1, 5 do
    hl.bind("SUPER + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
    hl.bind("ALT + SHIFT + " .. i,   hl.dsp.window.move({ workspace = i, follow = false }))
end

hl.bind("SUPER + right", hl.dsp.window.resize({ x = 10,  y = 0,   relative = true }))
hl.bind("SUPER + left",  hl.dsp.window.resize({ x = -10, y = 0,   relative = true }))
hl.bind("SUPER + up",    hl.dsp.window.resize({ x = 0,   y = -10, relative = true }))
hl.bind("SUPER + down",  hl.dsp.window.resize({ x = 0,   y = 10,  relative = true }))

-- Special workspace
hl.bind("SUPER + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind("ALT + SHIFT + S",   hl.dsp.window.move({ workspace = "special:magic", follow = false }))

hl.bind("SUPER + P",         hl.dsp.workspace.toggle_special("minimized"))                         -- preview minimized
hl.bind("SUPER + SHIFT + M", hl.dsp.window.move({ workspace = "special:minimized", follow = false })) -- minimize
hl.bind("SUPER + M",         hl.dsp.window.fullscreen({ mode = "maximized" }))                     -- fullscreen-maximize

-- Scroll through existing workspaces with super + scroll
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with super + LMB/RMB and dragging
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- screenshot
hl.bind("CONTROL + ALT + S", hl.dsp.exec_cmd(screenshotarea))
hl.bind("Print",             hl.dsp.exec_cmd("grimblast --notify --cursor copysave output"))
hl.bind("ALT + Print",       hl.dsp.exec_cmd("grimblast --notify --cursor copysave screen"))

-- Special keys (bindel = locked + repeating, bindl = locked)
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"),                       { locked = true })
hl.bind("XF86AudioPause",        hl.dsp.exec_cmd("playerctl play-pause"),                       { locked = true })
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),                             { locked = true })
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),                         { locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"),                      { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set +5%"),                      { locked = true })
