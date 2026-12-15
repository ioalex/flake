{ inputs, lib, ... }: {
  # Synaptics 06cb:009a (T480 / X1 Carbon Gen 6) is not in libfprint; python-validity
  # drives it and open-fprintd serves the fprintd D-Bus API on top.
  flake-file.inputs.validity-fingerprint = {
    url = "github:viktor-grunwaldt/t480-fingerprint-nixos";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.hardware.fingerprint = {
    nixos =
      { config, pkgs, ... }:
      let
        python-validity =
          inputs.validity-fingerprint.packages.${pkgs.stdenv.hostPlatform.system}.python-validity;
      in
      {
        imports = [ inputs.validity-fingerprint.nixosModules."06cb-009a-fingerprint-sensor" ];

        security.pam.services = {
          sudo.fprintAuth = true;
          # sudo-rs authenticates `sudo -i` against its own "sudo-i" service
          sudo-i = lib.mkIf config.security.sudo-rs.enable { fprintAuth = true; };
          polkit-1.fprintAuth = true;
          # fingerprint login at the greeter skips the password, gnome-keyring doesn't unlock.
          greetd.fprintAuth = false;
          # Noctalia's lock screen authenticates against "login", pam_fprintd there holds
          # the password prompt until it times out (noctalia#3277)
          login.fprintAuth = false;
        };

        services."06cb-009a-fingerprint-sensor" = {
          enable = true;
          backend = "python-validity";
        };

        # open-fprintd ships these, but systemd.packages ignores [Install]
        systemd.services = lib.genAttrs [ "open-fprintd-suspend" "open-fprintd-resume" ] (_: {
          wantedBy = [
            "suspend.target"
            "hibernate.target"
            "hybrid-sleep.target"
            "suspend-then-hibernate.target"
          ];
        });

        # The flake skips python-validity's udev rule, which enables USB autosuspend and
        # (re)starts python3-validity when the sensor re-enumerates (after its firmware
        # upload reboot or a resume)
        services.udev.packages = [
          (pkgs.runCommand "python-validity-udev" { } ''
            install -Dm644 ${python-validity}/lib/udev/rules.d/60-python-validity.rules \
              $out/lib/udev/rules.d/60-python-validity.rules
            substituteInPlace $out/lib/udev/rules.d/60-python-validity.rules \
              --replace-fail /bin/systemctl ${config.systemd.package}/bin/systemctl
          '')
        ];
      };

    persist.directories = [
      {
        directory = "/var/lib/python-validity";
        mode = "0700";
      }
    ];
  };
}
