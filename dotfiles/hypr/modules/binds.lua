local mod = "SUPER"

hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd("kitty"))
hl.bind("ALT + SPACE", hl.dsp.exec_cmd("qs ipc call islandSearch toggle"))
hl.bind("ALT + TAB", hl.dsp.focus({ last = true }))
hl.bind(mod .. " + E", hl.dsp.exec_cmd("uwsm app -- org.gnome.Nautilus.desktop"))
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mod .. " + L", hl.dsp.exec_cmd("qs ipc call lock lock"))
hl.bind(mod .. " + ESCAPE", hl.dsp.exec_cmd("qs ipc call islandPower toggle"))
hl.bind(mod .. " + V", hl.dsp.exec_cmd("qs ipc call islandClipboard toggle"))
hl.bind(mod .. " + W", hl.dsp.exec_cmd("qs ipc call islandWallpaper toggle"))
hl.bind(mod .. " + SHIFT + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P", hl.dsp.window.pseudo({ action = "toggle" }))

-- temporary bind
hl.bind(mod .. " + R", hl.dsp.exec_cmd("qs kill & qs -d"))
hl.bind(mod .. "+ SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))

for workspace = 1, 5 do
  hl.bind(mod .. " + " .. workspace, hl.dsp.focus({ workspace = workspace }))
  hl.bind(mod .. " + SHIFT + " .. workspace, hl.dsp.window.move({ workspace = workspace }))
end

local move_directions = {
  LEFT = "l",
  RIGHT = "r",
  UP = "u",
  DOWN = "d",
}

for key, direction in pairs(move_directions) do
  hl.bind(mod .. " + " .. key, hl.dsp.window.move({ direction = direction }))
end

hl.bind(mod .. " + SHIFT + UP", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + SHIFT + DOWN", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_down", hl.dsp.layout("move -col"))
hl.bind(mod .. " + mouse_up", hl.dsp.layout("move +col"))

-- Scroll columns within the current workspace.
hl.gesture({
  fingers = 3,
  direction = "horizontal",
  action = "scroll_move",
})

hl.gesture({
  fingers = 3,
  direction = "vertical",
  action = "workspace",
})

hl.bind("Print", hl.dsp.exec_cmd("hyprshot -m region --freeze"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region --freeze"))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 2%+"), {
  locked = true,
  repeating = true,
})
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"), {
  locked = true,
  repeating = true,
})
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), {
  locked = true,
  repeating = true,
})
local function bind_brightness(key, adjustment)
  local command = 'report=$(brightnessctl --class backlight --machine-readable set ' .. adjustment
    .. ') && qs ipc call islandBrightness update "$report" >/dev/null 2>&1'
  hl.bind(key, hl.dsp.exec_cmd(command), {
    locked = true,
    repeating = true,
  })
end

bind_brightness("XF86MonBrightnessUp", "5%+")
bind_brightness("XF86MonBrightnessDown", "5%-")
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("qs ipc call lock lock"), {
  locked = true,
})

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
