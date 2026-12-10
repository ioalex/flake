{
  den.aspects.hardware.amdGpu = {
    nixos = { pkgs, ... }: {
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

      # ROCm/HIP for local AI
      systemd.tmpfiles.rules = [ "L+ /opt/rocm - - - - ${pkgs.rocmPackages.clr}" ];

      environment.systemPackages = with pkgs; [
        nvtop
        vulkan-tools # vulkaninfo
        clinfo
      ];
    };

    # the GUI writes /etc/lact/config.yaml
    persist.directories = [ "/etc/lact" ];
  };
}
