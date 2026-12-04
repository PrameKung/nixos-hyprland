{ lib, ... }:

{
  # Keep rootless Docker available for manual starts without starting it at login.
  systemd.user.services.docker.wantedBy = lib.mkForce [ ];

  virtualisation.docker = {
    enable = false;
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };
}
