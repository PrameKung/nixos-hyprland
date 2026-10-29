hl.config({
  animations = {
    enabled = true,
  },
})

-- Use symmetric timing by default, with a decelerating curve for window movement.
hl.curve("easeInOut", { type = "bezier", points = { {0.42, 0}, {0.58, 1} } })
hl.curve("easeIn",    { type = "bezier", points = { {0.42, 0}, {1, 1} } })
hl.curve("easeOut",   { type = "bezier", points = { {0.22, 1}, {0.36, 1} } })

hl.animation({ leaf = "global",      enabled = true, speed = 4, bezier = "easeInOut" })
hl.animation({ leaf = "border",      enabled = true, speed = 3, bezier = "easeInOut" })

hl.animation({ leaf = "windows",     enabled = true, speed = 4,   bezier = "easeInOut" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 2.6, bezier = "easeOut", style = "popin 88%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2,   bezier = "easeIn",  style = "popin 88%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.5, bezier = "easeOut" })

hl.animation({ leaf = "fade",        enabled = true, speed = 2.5, bezier = "easeInOut" })
hl.animation({ leaf = "fadeIn",      enabled = true, speed = 2,   bezier = "easeOut" })
hl.animation({ leaf = "fadeOut",     enabled = true, speed = 2.4, bezier = "easeIn" })

hl.animation({ leaf = "layers",        enabled = true, speed = 3.5, bezier = "easeInOut", style = "fade" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 3.5, bezier = "easeInOut", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 2.8, bezier = "easeInOut", style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 2.5, bezier = "easeInOut" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 2,   bezier = "easeInOut" })

hl.animation({ leaf = "workspaces",    enabled = true, speed = 3.4, bezier = "easeInOut", style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 3.4, bezier = "easeInOut", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 3.4, bezier = "easeInOut", style = "slide" })

hl.animation({ leaf = "zoomFactor", enabled = true, speed = 4, bezier = "easeInOut" })
