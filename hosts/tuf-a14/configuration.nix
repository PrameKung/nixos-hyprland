{ heliumPackage, pkgs, unstable, ... }:

let
  # Keep the packages selected by this machine visible at the host level.
  packageSets = {
    desktopSession = with pkgs; [
      quickshell
      hypridle
      awww
      wallust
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
      nwg-look
      zathura
      imv
      mpv
      unstable.vesktop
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
      bubblewrap
      gh
      git
      lazygit
    ];

    pythonDevTools = with pkgs; [
      python3
      uv
    ];

    nodeDevTools = with pkgs; [
      nodejs
      bun
    ];

    goDevTools = with pkgs; [
      go
      gopls
      delve
      golangci-lint
    ];

    microcontrollerDevTools = with pkgs; [
      platformio
    ];

    virtualisation = with pkgs; [
      docker-compose
      docker-buildx
    ];

    devApplications = [
      unstable.codex
      unstable.pi-coding-agent
      unstable.zed-editor
    ];
  };
in
{
  imports = [
    ./hardware-configuration.nix

    ../../modules/system/boot.nix
    ../../modules/system/firmware.nix
    ../../modules/system/locale.nix
    ../../modules/system/networking.nix
    ../../modules/system/nix.nix
    ../../modules/system/nix-ld.nix

    ../../modules/desktop/hyprland.nix
    ../../modules/desktop/hyprland-scroll-overview.nix
    ../../modules/desktop/uwsm.nix
    ../../modules/desktop/ly.nix
    ../../modules/desktop/secret-storage.nix
    ../../modules/desktop/fonts.nix
    ../../modules/desktop/bluetooth.nix
    ../../modules/desktop/removable-media.nix

    ../../modules/hardware/asus.nix
    ../../modules/hardware/laptop-power.nix
    ../../modules/hardware/nvidia-offload.nix

    ../../modules/dev/git.nix
    ../../modules/dev/neovim.nix
    ../../modules/dev/platformio.nix

    # ../../modules/ai/llama-cpp.nix
    ../../modules/ai/strata-cli.nix

    ../../modules/virtualisation/docker.nix
    ../../modules/virtualisation/virtualbox.nix

    ../../users/pramekung/default.nix
    ../../users/pramekung/shell.nix
  ];

  networking.hostName = "luna";

  users.users.pramekung.extraGroups = [ "vboxusers" "dialout" ];

  # lspci reports AMD at 66:00.0 and NVIDIA at 01:00.0. NixOS PRIME bus IDs
  # use decimal values, so hexadecimal 66 becomes decimal 102.
  hardware.nvidia.prime = {
    amdgpuBusId = "PCI:102@0:0:0";
    nvidiaBusId = "PCI:1@0:0:0";
  };

  environment.systemPackages =
    packageSets.desktopSession
    ++ packageSets.shellTerminal
    ++ packageSets.graphical
    ++ packageSets.clipboardScreenshots
    ++ packageSets.neovimRuntime
    ++ packageSets.devTools
    ++ packageSets.pythonDevTools
    ++ packageSets.nodeDevTools
    ++ packageSets.goDevTools
    ++ packageSets.microcontrollerDevTools
    ++ packageSets.virtualisation
    ++ packageSets.devApplications;

  # Quickshell's lock screen authenticates through PamContext using this name.
  security.pam.services.quickshell.nodelay = true;

  # Keep this at the version used for the first installation of this host.
  system.stateVersion = "26.05";
}
