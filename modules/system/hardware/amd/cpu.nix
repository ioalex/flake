{
  den.aspects.hardware.amdCpu.nixos =
    { lib, ... }:
    {
      boot = {
        kernelModules = [ "kvm-amd" ];
        kernelParams = [ "amd_pstate=active" ];
      };
      hardware.cpu.amd.updateMicrocode = lib.mkDefault true;
    };
}
