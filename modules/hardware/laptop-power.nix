{ ... }:

{
  # asusctl is designed to cooperate with Power Profiles Daemon. Avoid
  # enabling TLP or another power manager alongside it to prevent conflicts.
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
}
