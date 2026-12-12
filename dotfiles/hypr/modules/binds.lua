-- Main modifier
local mod = "SUPER"

-- Launch applications
hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd("kitty --single-instance"))
hl.bind(mod .. " + E", hl.dsp.exec_cmd("uwsm app -- org.gnome.Nautilus.desktop"))

-- Quickshell panels
hl.bind("ALT + SPACE", hl.dsp.exec_cmd("qs ipc call islandSearch toggle"))
hl.bind(mod .. " + ESCAPE", hl.dsp.exec_cmd("qs ipc call islandPower toggle"))
hl.bind(mod .. " + V", hl.dsp.exec_cmd("qs ipc call islandClipboard toggle"))
hl.bind(mod .. " + W", hl.dsp.exec_cmd("qs ipc call islandWallpaper toggle"))

-- Window controls
hl.bind("ALT + TAB", hl.dsp.focus({ last = true }))
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mod .. " + SHIFT + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P", hl.dsp.window.pseudo({ action = "toggle" }))
-- Drag and resize windows with the mouse
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Move windows with the arrow keys
hl.bind(mod .. " + LEFT", hl.dsp.window.move({ direction = "l" }))
hl.bind(mod .. " + RIGHT", hl.dsp.window.move({ direction = "r" }))
hl.bind(mod .. " + UP", hl.dsp.window.move({ direction = "u" }))
hl.bind(mod .. " + DOWN", hl.dsp.window.move({ direction = "d" }))

-- Switch to a numbered workspace or move a window there
for workspace = 1, 5 do
  hl.bind(mod .. " + " .. workspace, hl.dsp.focus({ workspace = workspace }))
  hl.bind(mod .. " + SHIFT + " .. workspace, hl.dsp.window.move({ workspace = workspace }))
end

-- Switch to the previous or next workspace
hl.bind(mod .. " + SHIFT + UP", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + SHIFT + DOWN", hl.dsp.focus({ workspace = "e+1" }))

-- Switch workspaces with a three-finger vertical swipe
hl.gesture({ fingers = 3, direction = "vertical", action = "workspace" })

-- Scroll columns with the mouse wheel
hl.bind(mod .. " + mouse_down", hl.dsp.layout("move -col"))
hl.bind(mod .. " + mouse_up", hl.dsp.layout("move +col"))

-- Scroll columns with a three-finger horizontal swipe
hl.gesture({ fingers = 3, direction = "horizontal", action = "scroll_move" })

-- Screenshots
local screenshot = 'mkdir -p "$HOME/Pictures/Screenshots" && hyprshot -m region --freeze -o "$HOME/Pictures/Screenshots"'
hl.bind("Print", hl.dsp.exec_cmd(screenshot))
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd(screenshot))

-- Volume
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 2%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })

-- Brightness keys
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd('report=$(brightnessctl --class backlight --machine-readable set 5%+) && qs ipc call islandBrightness update "$report" >/dev/null 2>&1'), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd('report=$(brightnessctl --class backlight --machine-readable set 5%-) && qs ipc call islandBrightness update "$report" >/dev/null 2>&1'), { locked = true, repeating = true })

-- Session lock
hl.bind(mod .. " + L", hl.dsp.exec_cmd("qs ipc call lock lock"))
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("qs ipc call lock lock"), { locked = true })

-- Temporary reload shortcuts
hl.bind(mod .. " + R", hl.dsp.exec_cmd("qs kill & qs -d"))
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))
