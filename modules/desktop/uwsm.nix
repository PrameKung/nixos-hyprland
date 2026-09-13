{ ... }:

{
  # Start Hyprland through UWSM for systemd-managed Wayland sessions.
  programs.hyprland.withUWSM = true;
}
