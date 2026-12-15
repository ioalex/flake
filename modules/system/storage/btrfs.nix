{ den, lib, ... }:
let
  ceilSqrt =
    n:
    let
      go = r: if r * r >= n then r else go (r + 1);
    in
    if n <= 0 then 0 else go 1;
  opts = [
    "compress=zstd:1"
    "noatime"
  ];
  parseSwapGiB =
    size:
    let
      m = builtins.match "([0-9]+)Gi?B?" size;
    in
    if m == null then
      throw "storage.btrfsLayout: settings.storage.btrfsLayout.swapSize must look like \"72G\" (got ${size})"
    else
      lib.toInt (builtins.head m);
  subvol = mountpoint: {
    inherit mountpoint;
    mountOptions = opts;
  };
  # cfg is host.settings.storage.btrfsLayout.
  swapfileGiB =
    cfg:
    if cfg.swapSize != null then
      parseSwapGiB cfg.swapSize
    else if cfg.ramGiB != null then
      let
        ram = cfg.ramGiB;
        root = ceilSqrt ram;
      in
      if cfg.hibernate then ram + root else lib.max 4 root
    else
      16;
  swapfileSize = cfg: if cfg.swapSize != null then cfg.swapSize else "${toString (swapfileGiB cfg)}G";
in
{
  den.aspects.storage.btrfsLayout.settings = {
    disk = lib.mkOption {
      type = lib.types.strMatching "/dev/disk/by-id/.+";
      example = "/dev/disk/by-id/nvme-Vendor_Model_SERIAL";
      description = ''
        Disk disko lays out, as a stable /dev/disk/by-id path (/dev/nvmeXn1
        names can swap between boots).
      '';
    };

    serial = lib.mkOption {
      type = lib.types.str;
      description = "Serial number `disk` must contain; guards against pointing at the wrong disk.";
    };

    protectedSerials = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Serials of disks that must never be laid out (for example a Windows disk).";
    };

    ramGiB = lib.mkOption {
      type = lib.types.nullOr lib.types.ints.positive;
      default = null;
      description = "RAM in GiB, used to size the swapfile when `swapSize` is not set (null: 16G).";
    };

    hibernate = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Size the swapfile for hibernation (RAM plus sqrt(RAM)) instead of a small safety swap.";
    };

    swapSize = lib.mkOption {
      type = lib.types.nullOr (lib.types.strMatching "[0-9]+Gi?B?");
      default = null;
      example = "72G";
      description = "Pin the swapfile size (for example \"72G\"); overrides `ramGiB` and `hibernate`.";
    };

    diskGiB = lib.mkOption {
      type = lib.types.nullOr lib.types.ints.positive;
      default = null;
      description = "Disk size in GiB; when set, the swapfile must be at most a quarter of it.";
    };
  };

  den.aspects.storage.btrfsLayout.includes = [
    den.aspects.storage.disko
    den.aspects.storage.impermanence

    (
      { host, ... }:
      let
        inherit (cfg) disk serial;
        cfg = host.settings.storage.btrfsLayout;
        impermanent = host.settings.storage.impermanence.enable;
        protected = cfg.protectedSerials;
      in
      {
        nixos = {
          # Read by just new-host (nix eval), so its disk guards come from these settings.
          system.build.installGuard = {
            inherit serial;
            protectedSerials = protected;
          };

          assertions = [
            {
              assertion = lib.hasPrefix "/dev/disk/by-id/" disk;
              message = "storage.btrfsLayout: settings disk must be a /dev/disk/by-id/ path (got ${disk}); /dev/nvmeXn1 names can swap between boots.";
            }
            {
              assertion = lib.hasInfix serial disk;
              message = "storage.btrfsLayout: settings disk (${disk}) does not contain the expected serial ${serial}.";
            }
            {
              assertion = !(lib.any (s: lib.hasInfix s disk) protected);
              message = "storage.btrfsLayout: settings disk (${disk}) matches a protected disk serial. Refusing to lay out that disk.";
            }
            {
              # check if swap <= 1/4 of disk when diskGiB is set
              assertion = cfg.diskGiB == null || (swapfileGiB cfg) * 4 <= cfg.diskGiB;
              message = "storage.btrfsLayout: swap ${swapfileSize cfg} exceeds 1/4 of diskGiB (${toString (cfg.diskGiB or 0)}G). Pin a smaller settings.storage.btrfsLayout.swapSize, or set settings.storage.btrfsLayout.hibernate = false.";
            }
          ];

          disko.devices.disk.nixos = {
            type = "disk";
            device = disk;
            content = {
              type = "gpt";
              partitions = {
                ESP = {
                  size = "2G";
                  type = "EF00";
                  content = {
                    type = "filesystem";
                    format = "vfat";
                    mountpoint = "/boot";
                    mountOptions = [ "umask=0077" ];
                  };
                };

                root = {
                  size = "100%";
                  content = {
                    type = "btrfs";
                    extraArgs = [
                      "-f"
                      "-L"
                      "nixos"
                    ];
                    subvolumes = {
                      "@root" = subvol "/";
                      "@home" = subvol "/home";
                      "@nix" = subvol "/nix";
                      "@srv" = subvol "/srv";
                      "@docker" = subvol "/var/lib/docker";
                      "@containerd" = subvol "/var/lib/containerd";
                      "@log" = subvol "/var/log";
                      "@snapshots" = subvol "/.snapshots";
                      "@swap" = subvol "/.swapvol" // {
                        mountOptions = [ "noatime" ];
                        swap.swapfile = {
                          size = swapfileSize cfg;
                          priority = 1;
                        };
                      };
                    }
                    // lib.optionalAttrs impermanent { "@persist" = subvol "/persist"; };
                  };
                };
              };
            };
          };

          fileSystems = {
            "/var/log".neededForBoot = true;
          }
          // lib.optionalAttrs impermanent { "/persist".neededForBoot = true; };
        };
      }
    )
  ];
}
