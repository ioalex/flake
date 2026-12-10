{ inputs, lib, ... }: {
  flake-file.inputs.lanzaboote = {
    url = "github:nix-community/lanzaboote/v1.2.0";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.boot.secureBoot = {
    nixos = { pkgs, ... }: {
      imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

      boot.loader.systemd-boot.enable = lib.mkForce false;

      boot.lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
        # also enables allowUnsigned until keys exist, so the first generation can boot
        autoGenerateKeys.enable = true;
        autoEnrollKeys = {
          enable = true;
          autoReboot = true;
          # includeMicrosoftKeys defaults to true
        };
      };

      environment.systemPackages = [ pkgs.sbctl ];

      systemd.services.generate-sb-keys.unitConfig.RequiresMountsFor = [ "/var/lib/sbctl" ];
      systemd.services.prepare-sb-auto-enroll.unitConfig.RequiresMountsFor = [ "/var/lib/sbctl" ];
    };

    # preserve sbctl keys
    persist.directories = [
      {
        directory = "/var/lib/sbctl";
        mode = "0700";
      }
    ];
  };
}
