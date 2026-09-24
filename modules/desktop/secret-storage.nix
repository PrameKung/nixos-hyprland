{ ... }:

{
  # Store credentials for desktop applications such as browsers, VS Code,
  # and Git clients. Ly enables the matching PAM integration automatically,
  # allowing the login keyring to unlock when the user logs in.
  services.gnome.gnome-keyring.enable = true;
}
