# Secrets with sops-nix

`security.sops` is included on every host through `profiles.hosts.base`. It imports the sops-nix NixOS, nix-darwin and Home Manager modules and sets default secrets files. The modules do nothing until a `sops.secrets.<name>` is declared.

`security.sopsPasswords` is included on atlas. It decrypts `root-password` and `<user>-password` (for every host user) from `secrets/atlas.yaml` to `/run/secrets-for-users` before users are created, and points `hashedPasswordFile` at those paths. `/persist/secrets/*.passwd` is used only when that aspect is not included.

| File                 | Encrypted to          | Read by                                                            |
| -------------------- | --------------------- | ------------------------------------------------------------------ |
| `secrets/alex.yaml`  | alex                  | Home Manager on any host (`sops.secrets` in a `homeManager` block) |
| `secrets/atlas.yaml` | alex + atlas host key | atlas at boot (`sops.secrets` in a `nixos` block)                  |
| `secrets/mbp.yaml`   | alex + mbp host key   | mbp at activation (`sops.secrets` in a `darwin` block)             |

Recipients live in `.sops.yaml`. `alex` is `ssh-to-age` of `modules/users/id_ed25519.pub` (`age12kx…`). `atlas` and `mbp` are the age forms of each machine's SSH host key (`age1w0u…` and `age1r95…`).

Nothing sensitive is ever written by the flake: only the encrypted files in `secrets/` are committed. `*.agekey` and `keys.txt` are git-ignored. Flakes only see git-tracked files, so `git add secrets/<file>.yaml` before evaluating or installing.

## 1. Your age key (once per machine, mbp and later atlas)

The same SSH key is on every machine, but it has a passphrase. sops-nix and the `sops` CLI cannot prompt for one, so derive a plain age key from it and keep that file at `~/.config/sops/age/keys.txt`:

```sh
just secrets-init-key        # asks for the SSH key passphrase, refuses to overwrite
```

This runs `ssh-to-age -private-key -i ~/.ssh/id_ed25519` into `keys.txt` (mode 600). It prints the public recipient, which must equal `&alex` in `.sops.yaml`. `just secrets-age-pub` prints the same value from the public key in the repo, without a passphrase.

`keys.txt` is as sensitive as the SSH key: anyone holding it can decrypt every file encrypted to `&alex`. Back it up in KeePassXC. Home Manager sets `SOPS_AGE_KEY_FILE` to it, so `sops` finds it in new shells (the justfile recipes default to it too).

## 2. Atlas host key, before install

Atlas decrypts with its SSH host key. With the ephemeral root, the key must live in `/persist`, because `/etc/ssh/ssh_host_ed25519_key` is a symlink there and `security.sops` points `sops.age.sshKeyPaths` at the persisted key (`/persist` plus each ed25519 openssh host key path).

Pre-generate it on mbp and put its age form in `.sops.yaml` **before** you create `secrets/atlas.yaml` or run the installer:

```sh
ssh-keygen -t ed25519 -N "" -C root@atlas -f ./atlas_host_ed25519
just secrets-age-pub ./atlas_host_ed25519.pub     # → age1…, goes in .sops.yaml as &atlas
```

`.sops.yaml` already has an `&atlas` recipient (`age1w0u…`). Check it matches this key with the command above. If not, replace it, then run `just secrets-updatekeys` once `secrets/atlas.yaml` exists.

`just install-atlas` / `disko-install` formats, installs and unmounts in one step, so the host key cannot be placed on the disk _before_ that command (it would be wiped). After remounting and **before the first boot**, copy the pre-generated key — not a newly generated one — into `/persist` (see `docs/install.md`):

```sh
sudo install -d -m 755 /mnt/persist/etc/ssh
sudo cp atlas_host_ed25519     /mnt/persist/etc/ssh/ssh_host_ed25519_key
sudo cp atlas_host_ed25519.pub /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub
sudo chmod 600 /mnt/persist/etc/ssh/ssh_host_ed25519_key
sudo chmod 644 /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub
sudo chown root:root /mnt/persist/etc/ssh/ssh_host_ed25519_key /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub
```

A newly generated host key cannot decrypt secrets encrypted to `&atlas`, and with `mutableUsers = false` a failed decrypt locks every account. Keep the private `atlas_host_ed25519` out of git (KeePassXC only) once the copy is done.

## 3. mbp host key

mbp decrypts system secrets with `/etc/ssh/ssh_host_ed25519_key` (root, mode 600). `security.sops` sets `sops.age.sshKeyPaths` to that path; sops-nix's darwin module already defaults to it.

The age recipient is already in `.sops.yaml` as `&mbp` (`age1r95…`, from `ssh-to-age` of the host public key). Home Manager on mbp still uses your personal `keys.txt`, not the host key.

A macOS reinstall (or a `ssh-keygen` of the host key) mints a new key that cannot decrypt existing `secrets/mbp.yaml`:

```sh
just secrets-age-pub /etc/ssh/ssh_host_ed25519_key.pub   # → new age1…, replace &mbp in .sops.yaml
just secrets-updatekeys
```

## 4. `secrets/atlas.yaml` (required before install)

The file must contain yescrypt hashes for **both** `root-password` and `alex-password` before you install. Store a hash, never the plaintext password:

```sh
nix shell nixpkgs#mkpasswd --command mkpasswd -m yescrypt
just secrets-edit atlas
```

```yaml
alex-password: $y$j9T$…
root-password: $y$j9T$… # use a different password
```

Then `git add secrets/atlas.yaml`. A secret pointing at an untracked file fails evaluation with "path does not exist".

### Pre-install checks

Do these on mbp (or the installer) before the first boot:

```sh
# 1. The host public key is the &atlas recipient in .sops.yaml
just secrets-age-pub ./atlas_host_ed25519.pub
# must equal the `age1…` on the `&atlas` line

# 2. That private host key can decrypt the file, and both hashes are present
SOPS_AGE_SSH_PRIVATE_KEY_FILE=./atlas_host_ed25519 sops -d secrets/atlas.yaml
# the decrypted YAML must contain alex-password and root-password
```

`sops -d` can also use `SOPS_AGE_KEY_FILE=~/.config/sops/age/keys.txt` (alex's key) to edit or inspect the file; the host-key check above is the one that must pass for atlas to decrypt at boot.

## 5. Other secrets

Declare a secret in the aspect that uses it, for example:

```nix
den.aspects.myservice.nixos = { config, ... }: {
  sops.secrets."myservice/token" = { owner = "myservice"; };   # from secrets/atlas.yaml
  services.myservice.tokenFile = config.sops.secrets."myservice/token".path;
};
```

Use `sops.secrets.<name>.sopsFile = ../../secrets/other.yaml` to read another file. For user-level secrets, put `sops.secrets.<name> = { };` in a `homeManager` block (defaults to `secrets/alex.yaml`, decrypted with `keys.txt`).

## 6. If login fails

`users.mutableUsers` is false, so a missing or undeclrypted hash locks the account. Root is locked the same way if `root-password` cannot be decrypted, and `boot.initrd.systemd.emergencyAccess` is off, so emergency mode gives no shell either. SSH password login is off; the authorised public key still works if sshd comes up, but `sudo` needs the password.

Boot the installer USB, remount, and check the host key and the secrets file (full mount commands are in `docs/install.md`):

```sh
just secrets-age-pub /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub
# must still equal &atlas in .sops.yaml
SOPS_AGE_SSH_PRIVATE_KEY_FILE=/mnt/persist/etc/ssh/ssh_host_ed25519_key sops -d secrets/atlas.yaml
```

If the key is wrong, copy the pre-generated key into `/mnt/persist/etc/ssh` again (modes 600/644, owner root) and reboot. If the hashes are wrong, `just secrets-edit atlas`, `git add` the file, and rebuild from the installer (`just install-atlas` only if you intend to format again; otherwise remount and `nixos-install` / `nixos-rebuild` in the target). `/persist/secrets/*.passwd` is not read while `security.sopsPasswords` is included.

## Day to day

- Add or rotate a recipient: edit `.sops.yaml`, then `just secrets-updatekeys` (it asks per file).
- mbp system secrets (`darwin` block) are decrypted with `/etc/ssh/ssh_host_ed25519_key`. macOS owns the login password, so do not manage it with sops. A macOS reinstall regenerates the host key: run `just secrets-age-pub /etc/ssh/ssh_host_ed25519_key.pub`, replace `&mbp` in `.sops.yaml`, then `just secrets-updatekeys`.
- Rotate a leaked key: replace it in `.sops.yaml`, `just secrets-updatekeys`, then change the secret values themselves, since old file versions stay in git history.
