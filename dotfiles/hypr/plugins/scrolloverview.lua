hl.on("hyprland.start", function()
  hl.exec_cmd("hyprctl plugin load /etc/hyprland/plugins/scrolloverview.so")
end)

hl.config({
  plugin = {
    scrolloverview = {
      gesture_distance = 300,   -- how far is the "max" for the gesture
      scale = 0.7,              -- preferred overview scale
      workspace_gap = 24,
      layout = "vertical",      -- vertical, horizontal, or auto (per-monitor orientation)
      wallpaper = 0,            -- 0: global only, 1: per-workspace only, 2: both
      blur = false,              -- blur only the main overview wallpaper

      shadow = {
        enabled = false,
        range = 50,
      },
    },
  },
})

hl.bind("SUPER + TAB", function()
  hl.plugin.scrolloverview.overview("toggle")
end)
