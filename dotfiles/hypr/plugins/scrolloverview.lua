hl.on("hyprland.start", function()
  hl.exec_cmd("hyprctl plugin load /etc/hyprland/plugins/scrolloverview.so")
end)

hl.bind("SUPER + G", function()
  hl.plugin.scrolloverview.overview("toggle")
end)
