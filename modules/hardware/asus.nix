{ ... }:

{
  # Enables the ASUS control daemon and installs the asusctl CLI.
  services.asusd.enable = true;

  # The packaged unit writes its state under /etc/asusd and requires the
  # directory to exist before systemd creates the service mount namespace.
  systemd.services.asusd.serviceConfig.ConfigurationDirectory = "asusd";
}
