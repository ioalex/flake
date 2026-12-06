{ inputs, lib, ... }:
{
  flake-file.inputs.preservation.url = "github:nix-community/preservation";

  den.default.nixos.imports = [ inputs.preservation.nixosModules.default ];

  den.aspects.storage.impermanence = {
    settings.enable = lib.mkEnableOption "an ephemeral root: @root is recreated empty at every boot and state lives in /persist";

    includes = [
      (
        { host, ... }:
        lib.optionalAttrs (host.class == "nixos" && host.settings.storage.impermanence.enable) {
          nixos =
            {
              config,
              options,
              utils,
              ...
            }:
            let
              dev = config.fileSystems."/".device;
              devUnit = "${utils.escapeSystemdPath dev}.device";
            in
            {
              config = lib.mkMerge [
                {
                  assertions = [
                    {
                      assertion = config.fileSystems ? "/persist" && config.fileSystems."/persist".neededForBoot;
                      message = "storage.impermanence: /persist must be a filesystem with neededForBoot (storage.btrfsLayout adds it).";
                    }
                  ];

                  # old roots are kept (latest 3)
                  boot.initrd.systemd.services.rollback-root = {
                    description = "Recreate the @root subvolume empty";
                    wantedBy = [ "initrd.target" ];
                    before = [ "sysroot.mount" ];
                    requires = [ devUnit ];
                    after = [
                      devUnit
                      "local-fs-pre.target"
                    ];
                    unitConfig.DefaultDependencies = false;
                    serviceConfig.Type = "oneshot";
                    script = ''
                      mkdir -p /btrfs_tmp
                      mount -t btrfs -o subvolid=5 ${dev} /btrfs_tmp
                      trap 'umount /btrfs_tmp' EXIT
                      if [[ -e /btrfs_tmp/@root ]]; then
                        mkdir -p /btrfs_tmp/old_roots
                        ts=$(date --date="@$(stat -c %Y /btrfs_tmp/@root)" +%Y-%m-%d_%H-%M-%S)
                        mv /btrfs_tmp/@root "/btrfs_tmp/old_roots/$ts"
                      fi
                      ls -1 /btrfs_tmp/old_roots | sort | head -n -3 | while read -r old; do
                        btrfs subvolume delete --recursive "/btrfs_tmp/old_roots/$old"
                      done
                      btrfs subvolume create /btrfs_tmp/@root
                    '';
                  };

                  preservation = {
                    enable = true;
                    preserveAt."/persist" = {
                      directories = [
                        {
                          directory = "/var/lib/nixos";
                          inInitrd = true;
                        }
                        "/var/lib/systemd/timers"
                        "/var/lib/systemd/rfkill"
                        "/var/lib/systemd/pstore"
                        {
                          directory = "/var/lib/systemd/timesync";
                          user = "systemd-timesync";
                          group = "systemd-timesync";
                        }
                      ];
                      files = [
                        {
                          file = "/etc/machine-id";
                          how = "symlink";
                          inInitrd = true;
                          configureParent = true;
                        }
                        {
                          file = "/var/lib/systemd/random-seed";
                          how = "symlink";
                          inInitrd = true;
                          configureParent = true;
                        }
                      ];
                    };
                  };

                  # first boot generates the machine-id, commit service saves it to /persist
                  boot.initrd.systemd.tmpfiles.settings.preservation."/sysroot/persist/etc/machine-id".f.argument =
                    "uninitialized";
                  systemd.services.systemd-machine-id-commit = {
                    unitConfig.ConditionPathIsMountPoint = [
                      ""
                      "/persist/etc/machine-id"
                    ];
                    serviceConfig.ExecStart = [
                      ""
                      "${config.systemd.package}/bin/systemd-machine-id-setup --commit --root /persist"
                    ];
                  };

                  users.mutableUsers = false;
                  users.users =
                    lib.mapAttrs' (
                      _: u:
                      lib.nameValuePair u.userName {
                        hashedPasswordFile = lib.mkDefault "/persist/secrets/${u.userName}.passwd";
                      }
                    ) host.users
                    // {
                      root.hashedPasswordFile = "/persist/secrets/root.passwd";
                    };
                }
                (lib.optionalAttrs (options ? sops) {
                  sops.age.sshKeyPaths = [ "/persist/etc/ssh/ssh_host_ed25519_key" ];
                })
              ];
            };
        }
      )
    ];
  };
}
