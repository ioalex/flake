{
  den.aspects.hardware.amdGpu.nixos =
    { pkgs, ... }:
    {
      hardware.amdgpu = {
        initrd.enable = true;
        opencl.enable = true;
        overdrive.enable = true;
      };

      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };

      services.lact.enable = true;
      # the GUI writes /etc/lact/config.yaml
      preservation.preserveAt."/persist".directories = [ "/etc/lact" ];

      # ROCm/HIP for local AI
      systemd.tmpfiles.rules = [
        "L+ /opt/rocm - - - - ${pkgs.rocmPackages.clr}"
      ];

      environment.systemPackages = with pkgs; [
        nvtopPackages.amd
        vulkan-tools # vulkaninfo
        clinfo
      ];
    };
}
