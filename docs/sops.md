# Secrets with sops-nix

`security.sops` is included on every host through `profiles.hosts.base`. It imports the sops-nix NixOS, nix-darwin and Home Manager modules and sets default secrets files. The modules do nothing until a `sops.secrets.<name>` is declared.

`security.sopsPasswords` is also included in `modules/profiles/host/base.nix`, so every NixOS host gets it (it is a no-op on darwin). It decrypts `root-password` and `<user>-password` (for every host user) from `secrets/<host>.yaml` to `/run/secrets-for-users` before users are created, and points `hashedPasswordFile` at those paths. Every new NixOS host therefore needs a `secrets/<host>.yaml` (and a `.sops.yaml` rule for it) containing `root-password` and a `<user>-password` for each of its users before it will evaluate.

The old `/persist/secrets/<user>.passwd` fallback in `modules/system/storage/impermanence.nix` can no longer trigger: it applies only to a user whose sops secret is absent, and `sopsPasswords` now defines one for root and every host user. Nothing reads `/persist/secrets`; the code is dead and can be deleted whenever you like.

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

Pre-generate it on mbp and put its age form in `.sops.yaml` **before** you create `secrets/atlas.yaml` or run the installer. Keep the private key outside the repo (`atlas_host_ed25519*` is git-ignored if you leave it in the checkout):

```sh
ssh-keygen -t ed25519 -N "" -C root@atlas -f ./atlas_host_ed25519
just secrets-age-pub ./atlas_host_ed25519.pub     # → age1…, goes in .sops.yaml as &atlas
```

`.sops.yaml` already has an `&atlas` recipient (`age1w0u…`). Check it matches this key with the command above. If not, replace it, then run `just secrets-updatekeys` once `secrets/atlas.yaml` exists.

`just install-atlas` now places the key for you. The format step wipes the disk, so the recipe passes the key to `disko-install --extra-files`, which copies it into the freshly mounted `@persist` subvolume (`persist/etc/ssh/ssh_host_ed25519_key`, mode 600, and `.pub`, mode 644, both root-owned) after disko has formatted and mounted everything and before `nixos-install` runs:

```sh
just install-atlas S7ZNNJ0Y800937X ./atlas_host_ed25519    # second argument defaults to ./atlas_host_ed25519
```

Before it formats anything the recipe refuses to continue unless the key and its `.pub` exist, the key's age form equals `&atlas` in `.sops.yaml`, `secrets/atlas.yaml` exists, and the key can decrypt both `root-password` and `alex-password`. If you install by hand instead (disko mount, then `nixos-install`), copy the key yourself, as in `docs/install.md` section 3.

A newly generated host key cannot decrypt secrets encrypted to `&atlas`, and with `mutableUsers = false` a failed decrypt locks every account. Keep the private `atlas_host_ed25519` out of git (KeePassXC only) once the install has finished.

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

`just install-atlas` runs these itself. To run them by hand on mbp (or the installer) before the first boot:

```sh
# 1. The host public key is the &atlas recipient in .sops.yaml
just secrets-age-pub ./atlas_host_ed25519.pub
# must equal the `age1…` on the `&atlas` line

# 2. That private host key can decrypt the file, and both hashes are present
SOPS_AGE_KEY="$(ssh-to-age -private-key -i ./atlas_host_ed25519)" sops -d secrets/atlas.yaml
# the decrypted YAML must contain alex-password and root-password
```

`just install-atlas` runs both checks itself and refuses to format the disk if either fails. Use `ssh-to-age -private-key` as above: sops's `SOPS_AGE_SSH_PRIVATE_KEY_FILE` only decrypts files encrypted to an `ssh-ed25519` recipient, not to the `age1…` recipients that `ssh-to-age` produces.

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

## 5a. Syncthing device identity (`secrets/syncthing/<host>.yaml`)

`modules/services/syncthing.nix` ships each host's Syncthing `cert.pem` and `key.pem` from `secrets/syncthing/<host>.yaml`, so a rebuilt machine keeps its device ID (`syncthingId` in `hosts/<host>/default.nix`). Home Manager's sops-nix decrypts the file with your personal age key; the host's age key is also a recipient, so the host can still decrypt after a rebuild even before `keys.txt` is restored. The Syncthing module then copies the files into its config directory (mode 400) before it starts.

Each host is independent. Nothing is wired for a host until `secrets/syncthing/<host>.yaml` exists and is `git add`ed (a git flake does not see untracked files). The other host is unaffected: adding mbp's file does not require atlas's, and the other way around. The YAML keys in each file are `cert` and `key`.

You need `~/.config/sops/age/keys.txt` first (`just secrets-init-key` if it is missing). Its public recipient must match `&alex` in `.sops.yaml`.

1. Find that host's current files. Ask Syncthing instead of guessing: `syncthing paths` prints the config directory.
   - mbp: `~/Library/Application Support/Syncthing/` (Home Manager's fixed path on macOS).
   - atlas (and the old Arch install): `~/.local/state/syncthing/` if it holds `config.xml`, otherwise `~/.config/syncthing/`. This is the same rule Home Manager uses.
2. Note the device ID you must keep: `syncthing device-id --home <that directory>`. It must equal `syncthingId` in the host file (mbp `HRKJQJA…`, atlas `BA35ZP7…`). Never put another machine's files in the wrong host file.
3. Encrypt the files into the per-host secret (do not paste private key material into a chat or a log). On the host itself, with `keys.txt` in place:

   ```bash
   just secrets-edit syncthing/mbp   # or syncthing/atlas
   ```

   and add them as block scalars, indented under their key and with nothing after the last line:

   ```yaml
   cert: |
     -----BEGIN CERTIFICATE-----
     ...
     -----END CERTIFICATE-----
   key: |
     -----BEGIN EC PRIVATE KEY-----
     ...
     -----END EC PRIVATE KEY-----
   ```

   Cut-and-paste is fine; for example indent the output of `cat "$dir/cert.pem"`. For atlas, copy the files off the machine (or the Arch backup) with `scp`; do not leave the copies on disk afterwards (`shred -u`/`trash` them). Recipients are set by the `secrets/syncthing/<host>.yaml` rules in `.sops.yaml` (`&alex` plus that host).

4. `git add secrets/syncthing/<host>.yaml`, `just check`, then switch on that host. After the switch:
   - `syncthing device-id --home <config directory>` still prints the same ID, or in the GUI: Actions > Show ID. `syncthing cli show system` (from `myID`) works too while the daemon runs.
   - `ls -l <config directory>/{cert,key}.pem` shows mode 400 and the other peers still show this device as connected.
5. If the ID changed, do not accept it on the other host: restore the files you had before in the config directory and fix the secret.

Start-up order:

- Linux: the user unit `syncthing.service` is `After`, `Wants` and `Requires` `sops-nix.service`, so it only starts after the secrets are decrypted. `sops-nix` failing (for example no `~/.config/sops/age/keys.txt`) stops Syncthing from starting with a new identity.
- macOS: launchd cannot order agents, so the Syncthing agent runs a small wrapper first: it waits up to 60 s for both decrypted files (`~/.config/sops-nix/secrets/syncthing-{cert,key}`) and then runs Home Manager's normal wrapper, which copies them and starts Syncthing. If they never show up it exits non-zero and launchd restarts it (Syncthing is not started without the keys). Check `~/Library/Logs/Syncthing/syncthing-stderr.log` and `~/Library/Logs/SopsNix/stderr`.

## 6. If login fails

`users.mutableUsers` is false, so a missing or undeclrypted hash locks the account. Root is locked the same way if `root-password` cannot be decrypted, and `boot.initrd.systemd.emergencyAccess` is off, so emergency mode gives no shell either. SSH password login is off; the authorised public key still works if sshd comes up, but `sudo` needs the password.

Boot the installer USB, remount, and check the host key and the secrets file (full mount commands are in `docs/install.md`):

```sh
just secrets-age-pub /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub
# must still equal &atlas in .sops.yaml
SOPS_AGE_KEY="$(ssh-to-age -private-key -i /mnt/persist/etc/ssh/ssh_host_ed25519_key)" sops -d secrets/atlas.yaml
```

If the key is wrong, copy the pre-generated key into `/mnt/persist/etc/ssh` again (modes 600/644, owner root) and reboot. If the hashes are wrong, `just secrets-edit atlas`, `git add` the file, and rebuild from the installer (`just install-atlas` only if you intend to format again; otherwise remount and `nixos-install` / `nixos-rebuild` in the target). `/persist/secrets/*.passwd` is never read: `security.sopsPasswords` is always included.

## Day to day

- Add or rotate a recipient: edit `.sops.yaml`, then `just secrets-updatekeys` (it asks per file).
- mbp system secrets (`darwin` block) are decrypted with `/etc/ssh/ssh_host_ed25519_key`. macOS owns the login password, so do not manage it with sops. A macOS reinstall regenerates the host key: run `just secrets-age-pub /etc/ssh/ssh_host_ed25519_key.pub`, replace `&mbp` in `.sops.yaml`, then `just secrets-updatekeys`.
- Rotate a leaked key: replace it in `.sops.yaml`, `just secrets-updatekeys`, then change the secret values themselves, since old file versions stay in git history.
