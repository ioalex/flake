{ inputs, lib, ... }:
let
  secretsDir = ../../../../secrets;
in
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem = { pkgs, ... }: {
    make-shells.default.packages = with pkgs; [
      sops
      age
      ssh-to-age
    ];
  };

  # nixos:   system secrets, decrypted with the host SSH key
  #          with impermanence, age.sshKeyPaths is /persist plus each ed25519
  #          openssh host key path - otherwise sops-nix's default
  # darwin:  system secrets, decrypted with the host SSH key
  # hm:      user secrets, decrypted with personal age key at login
  den.aspects.security.sops = {
    nixos.imports = [ inputs.sops-nix.nixosModules.sops ];

    darwin = {
      imports = [ inputs.sops-nix.darwinModules.sops ];
      # sops-nix's darwin default is already this path (hardcoded darwinSSHKeys).
      sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    };

    # host secrets
    includes = [
      ({ host, ... }: {
        ${host.class}.sops.defaultSopsFile = lib.mkDefault (secretsDir + "/${host.name}.yaml");
      })
      (
        { host, ... }:
        lib.optionalAttrs (host.class == "nixos") {
          nixos = { config, ... }: {
            # ephemeral root: the host key is a symlink into /persist (see ssh.nix).
            # without impermanence, leave sops-nix's default (openssh hostKeys).
            sops.age.sshKeyPaths = lib.mkIf host.settings.storage.impermanence.enable (
              map (k: "/persist${k.path}") (lib.filter (k: k.type == "ed25519") config.services.openssh.hostKeys)
            );
          };
        }
      )
    ];

    # user secrets, readable only by the personal age key
    provides.to-users.homeManager = { config, ... }: {
      imports = [ inputs.sops-nix.homeManagerModules.sops ];

      sops = {
        defaultSopsFile = lib.mkDefault (secretsDir + "/${config.home.username}.yaml");
        age.keyFile = lib.mkDefault "${config.xdg.configHome}/sops/age/keys.txt";
      };

      # allow sops to find the same key (on macos it would look in
      # ~/Library/Application Support otherwise)
      home.sessionVariables.SOPS_AGE_KEY_FILE = config.sops.age.keyFile;
    };
  };
}
