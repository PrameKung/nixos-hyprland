hl.config({
  decoration = {
    blur = {
      enabled = true,
      size = 4,
      passes = 5,
      noise = 0.02,
      contrast = 1.02,
      brightness = 0.95,
      vibrancy = 0.15,
      vibrancy_darkness = 0.1,
    },
    shadow = {
      enabled = true,
    },
    rounding = 12,
  },

  general = {
    border_size = 0,
    col = {
      active_border = "rgba(00000000)",
      inactive_border = "rgba(00000000)",
    },
    resize_on_border = true,
    extend_border_grab_area = 15,
    gaps_in = 4,
    gaps_out = 8,
    layout = "scrolling",
  },

  -- Dwindle settings; unused while the scrolling layout is active.
  -- dwindle = {
  --   force_split = 2,
  -- },

  input = {
    touchpad = {
      natural_scroll = true,
      scroll_factor = 0.15,
    },
    follow_mouse = 2,
    kb_layout = "us,th",
    kb_options = "grp:caps_toggle",
  },
})

-- hl.layer_rule({
--   name = "blur-quickshell-power-menu",
--   match = { namespace = "^quickshell-power-menu$" },
--   blur = true,
--   ignore_alpha = 0.02,
-- })
