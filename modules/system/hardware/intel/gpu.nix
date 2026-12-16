{
  den.aspects.hardware.intelGpu.nixos = { pkgs, ... }: {
    hardware.graphics.enable = true;

    environment.systemPackages = with pkgs; [
      intel-gpu-tools # intel_gpu_top
      nvtop
      vulkan-tools # vulkaninfo
    ];
  };
}
