{ den, lib, ... }:
let
  vendor = lib.types.nullOr (
    lib.types.enum [
      "amd"
      "intel"
      "nvidia"
      "apple"
    ]
  );
in
{
  den.aspects.hardware.settings = {
    cpu.vendor = lib.mkOption {
      type = vendor;
      default = null;
      description = "CPU vendor; autoConfig includes the matching hardware.*Cpu aspect.";
    };
    gpu.vendor = lib.mkOption {
      type = vendor;
      default = null;
      description = "GPU vendor; autoConfig includes the matching hardware.*Gpu aspect.";
    };
  };

  den.aspects.hardware.autoConfig.includes = [
    (
      { host, ... }:
      let
        inherit (host.settings.hardware) cpu gpu;
        inherit (den.aspects) hardware;
      in
      {
        includes =
          # Room for nvidia/apple aspects later
          lib.optionals (cpu.vendor == "amd") [ hardware.amdCpu ]
          ++ lib.optionals (cpu.vendor == "intel") [ hardware.intelCpu ]
          ++ lib.optionals (gpu.vendor == "amd") [ hardware.amdGpu ]
          ++ lib.optionals (gpu.vendor == "intel") [ hardware.intelGpu ];
      }
    )
  ];
}
