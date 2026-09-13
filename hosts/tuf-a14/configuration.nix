{ heliumPackage, pkgs, unstable, ... }:

let
  # Keep the packages selected by this machine visible at the host level.
  packageSets = {
    desktopSession = with pkgs; [
      quickshell
      hypridle
      awww
      brightnessctl
    ];

    shellTerminal = with pkgs; [
      eza
      kitty
      starship
      zsh-autosuggestions
      zsh-syntax-highlighting
    ];

    graphical = with pkgs; [
      firefox
      heliumPackage
      vscode
      easyeffects
      nautilus
      zathura
      imv
      mpv
      vesktop
      mission-center
    ];

    clipboardScreenshots = with pkgs; [
      wl-clipboard
      cliphist
      hyprshot
      libnotify
    ];

    neovimRuntime = with pkgs; [
      neovim
      gcc
      gnumake
      tree-sitter
      curl
      unzip
      ripgrep
      fd
    ];

    devTools = with pkgs; [
      gh
      git
      lazygit
      uv
      python3
      nodejs
      bun
    ];

    virtualisation = with pkgs; [
      docker-compose
      docker-buildx
    ];

    devApplications = [
      unstable.codex
      unstable.zed-editor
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
    ../../modules/desktop/uwsm.nix
    ../../modules/desktop/ly.nix
    ../../modules/desktop/fonts.nix

    ../../modules/hardware/asus.nix

    ../../modules/dev/git.nix
    ../../modules/dev/neovim.nix

    ../../modules/virtualisation/docker.nix

    ../../users/pramekung/default.nix
    ../../users/pramekung/shell.nix
  ];

  networking.hostName = "luna";

  environment.systemPackages =
    packageSets.desktopSession
    ++ packageSets.shellTerminal
    ++ packageSets.graphical
    ++ packageSets.clipboardScreenshots
    ++ packageSets.neovimRuntime
    ++ packageSets.devTools
    ++ packageSets.virtualisation
    ++ packageSets.devApplications;

  users.users.pramekung.extraGroups = [ "docker" ];

  # Keep this at the version used for the first installation of this host.
  system.stateVersion = "26.05";
}
