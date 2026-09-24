{ ... }:

{
  # Provide disk discovery/mounting and GVfs integrations for file managers
  # such as Nautilus outside a full GNOME desktop session.
  services.udisks2.enable = true;
  services.gvfs.enable = true;
}
