{ pkgs, unstable, ... }:

let
  # Keep the packages selected by this machine visible at the host level.
  packageSets = {
    core = with pkgs; [
      firefox
      kitty
      neovim
    ];

    desktop = with pkgs; [
      awww
      quickshell
    ];

    dev = with pkgs; [
      gh
      git
      unstable.codex
    ];
  };
in
{
  imports = [
    ./hardware-configuration.nix

    ../../modules/system/boot.nix
    ../../modules/system/locale.nix
    ../../modules/system/networking.nix
    ../../modules/system/nix.nix

    ../../modules/desktop/hyprland.nix

    ../../users/pramekung/default.nix
  ];

  networking.hostName = "luna";

  environment.systemPackages =
    packageSets.core
    ++ packageSets.desktop
    ++ packageSets.dev;

  # Keep this at the version used for the first installation of this host.
  system.stateVersion = "26.05";
}
