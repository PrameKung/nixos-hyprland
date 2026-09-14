{ config, ... }:

{
  # Keep the integrated GPU as the default and load NVIDIA only for PRIME
  # render-offload workloads.
  services.xserver.videoDrivers = [
    "amdgpu"
    "nvidia"
  ];

  hardware.nvidia = {
    # Required by Wayland compositors and PRIME render offload.
    modesetting.enable = true;

    # Blackwell/RTX 50-series GPUs require NVIDIA's open kernel modules.
    open = true;

    # Prefer the newest packaged driver for this new GPU generation.
    package = config.boot.kernelPackages.nvidiaPackages.latest;

    # Power down the dGPU when no offloaded application is using it.
    powerManagement.finegrained = true;

    prime.offload = {
      enable = true;
      enableOffloadCmd = true;
    };
  };
}
