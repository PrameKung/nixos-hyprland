hl.config({
  misc = {
    -- Keep desktop windows visible behind the transparent session-lock surface.
    session_lock_xray = true,
  },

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
    accel_profile = "adaptive",
    touchpad = {
      natural_scroll = true,
      scroll_factor = 0.15,
    },
    follow_mouse = 2,
    kb_layout = "us,th",
    kb_options = "grp:caps_toggle",
  },
})

-- Approximate Windows Enhance pointer precision at the default pointer speed (1600 DPI).
hl.device({
  name = "logitech-usb-receiver",
  accel_profile = "custom 0.3431164009 0.000 0.307 0.615 1.077 1.539 2.002 2.505 3.208 3.910 4.613 5.315 6.018 6.720 7.423 8.125 8.828 9.530 10.233 10.935 12.387",
})
