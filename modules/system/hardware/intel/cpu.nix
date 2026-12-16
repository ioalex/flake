{
  den.aspects.hardware.intelCpu.nixos = { lib, ... }: {
    boot.kernelModules = [ "kvm-intel" ];
    hardware.cpu.intel.updateMicrocode = lib.mkDefault true;
  };
}
