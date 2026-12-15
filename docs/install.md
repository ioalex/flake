# Installing the den

This is the atlas install and setup guide for this repository. It replaces the short standalone-Nix notes that used to live in `~/Sync/nix/docs/install.org`, and adds the NixOS install flow used by `just new-host <name>`. The same recipe installs any NixOS host in the flake (atlas, midas, or one you add later); atlas is the worked example.

Login passwords on NixOS hosts are yescrypt hashes in `secrets/<host>.yaml` (`security.sopsPasswords`, included from `profiles/host/base.nix`). For atlas that is `secrets/atlas.yaml` with `alex-password` and `root-password`, decrypted at first boot by sops-nix with the SSH host key in `/persist/etc/ssh`. Prepare that file and the host key **before** you install — see `docs/sops.md`. Do not use `passwd`: `/etc/shadow` lives on the ephemeral root and is wiped at every boot.

Atlas is built from the `nixpkgs-nixos` input (`nixos-unstable`, the channel that passes the NixOS tests) through `instantiate` in `modules/hosts/atlas/default.nix`. Other inputs and future hosts stay on the default `nixpkgs` (`nixpkgs-unstable`).

## Standalone Nix (non-NixOS machines)

Use this on a machine that is not already NixOS — for example a fresh macOS install, or a Linux box you have not rebuilt yet. The recipe is idempotent: it skips if `nix` is already on `PATH`.

```sh
just install-nix
```

That prints the command it is about to run (a remote Determinate Nix installer script, with sudo) and asks for confirmation. The old `~/Sync/nix` guide used the upstream `artifacts.nixos.org/nix-installer`; this den uses Determinate, matching mbp.

After Nix is installed, from a checkout of this repo:

```sh
just switch   # runs write-flake first, then rebuilds
```

## Installing atlas (NixOS)

Do this from the NixOS installer ISO, with this repo available (clone it, so `flake.nix` and `flake.lock` come with it). The Windows disk must never be formatted.

`flake.nix` and `flake.lock` are committed. `just switch` runs `just write-flake` first, so `flake.nix` is regenerated from the modules. `secrets/atlas.yaml` must already exist, be git-tracked, and contain `alex-password` and `root-password` — evaluation and the first boot both need it. Prepare the host key and secrets file (section 0) before you format the disk; `just new-host atlas` re-checks both.

### 0. Prepare secrets and the host key

Do this on mbp (or any machine with the den) **before** you format the disk. Details are in `docs/sops.md`.

1. `just secrets-init-key` if `~/.config/sops/age/keys.txt` does not exist yet.
2. Pre-generate the atlas host key (`ssh-keygen -t ed25519 -N "" -C root@atlas -f ./atlas_host_ed25519`) and confirm `just secrets-age-pub ./atlas_host_ed25519.pub` equals `&atlas` in `.sops.yaml`.
3. `just secrets-edit atlas` and add `alex-password` and `root-password` (each from `mkpasswd -m yescrypt`; use different passwords). `git add secrets/atlas.yaml` (and `.sops.yaml` if you changed it).
4. Confirm the host key can decrypt the file:

```sh
just secrets-age-pub ./atlas_host_ed25519.pub    # must equal &atlas
SOPS_AGE_KEY="$(ssh-to-age -private-key -i ./atlas_host_ed25519)" sops -d secrets/atlas.yaml
# decrypted YAML must contain alex-password and root-password
```

Take `atlas_host_ed25519` and `atlas_host_ed25519.pub` with you to the installer (not in git; `atlas_host_ed25519*` is git-ignored). `just new-host` copies them into `/persist` for you during the install (section 2) and repeats the two checks above before it formats anything.

### 1. Confirm the disk

Atlas may only format the Samsung 9100 PRO whose serial is `S7ZNNJ0Y800937X`. The Windows disk is serial `S7YFNJ0YB08170V` — do not touch it.

```sh
ls -l /dev/disk/by-id/ | grep -E 'S7ZNNJ0Y800937X|S7YFNJ0YB08170V'
```

The flake path is the `nvme-Samsung_…_S7ZNNJ0Y800937X` name (not the `nvme-eui.…` name, and not a `-part*` entry). If the model string differs from `settings.storage.btrfsLayout.disk` in `modules/hosts/atlas/default.nix`, fix it there before proceeding (`serial` and `protectedSerials` sit beside it); evaluation will fail if the serial does not match.

### 1b. Prepare Secure Boot in firmware

Do this **before** the first boot of the new system (before formatting is fine). Menu names vary by motherboard — look for Secure Boot, Key Management, or similar.

1. Enter the UEFI/BIOS setup.
2. Clear or delete the existing Secure Boot keys (Platform Key / PK, KEK, and db). That puts the firmware in Setup Mode, which systemd-boot needs in order to enroll new keys later.
3. Leave Secure Boot **enforcement off**. Do not turn it on until the keys have been enrolled and verified (section 4).
4. If Windows BitLocker is on, have the BitLocker recovery key ready. Replacing Secure Boot keys usually triggers a recovery prompt the next time Windows boots.

If a later boot fails with a Secure Boot or invalid-signature error, go back into the BIOS and disable enforcement. That is enough to get back in; you do not need to reformat.

### 2. Format, seed `/persist` and install

```sh
just new-host atlas S7ZNNJ0Y800937X ./atlas_host_ed25519
```

The first argument is the host name (any `nixosConfiguration`; the recipe refuses anything else and lists the ones it knows). The second is the disk serial, and the third is the path to the pre-generated host key (its `.pub` must sit beside it); it defaults to `./<name>_host_ed25519`.

Nothing host-specific lives in the justfile. The recipe reads the disk, its serial, the protected serials, whether the host has `/persist` and where its Secure Boot keys live from the flake (`settings.storage.btrfsLayout` and the host's aspects), so a new host only needs those settings, an `ageKey` and a secrets file.

Before anything is formatted the recipe refuses to run unless:

- the serial is on the command line, matches the flake disk, matches `lsblk`, and is not one of the host's `protectedSerials` (for atlas, the Windows disk), and the flake disk is not still a `TODO` placeholder;
- the host key and its `.pub` exist, and the key's age form equals `&<name>` in `.sops.yaml`;
- `secrets/<name>.yaml` exists and that host key can decrypt `root-password` and `alex-password` from it.

It then archives the flake into the store as root (newer Nix otherwise fails with a missing `/nix/store/…-source`), garbage-collects the ISO's store, and runs `disko --mode destroy,format,mount --flake .#atlas`, which wipes only the serial-pinned flake disk and mounts every subvolume under `/mnt` (`@persist` at `/mnt/persist`). It does not use `disko-install`, because that builds the whole closure in the live ISO's RAM-backed store first and runs out of space (`No space left on device`). After checking `/mnt`, `/mnt/boot`, `/mnt/nix` and `/mnt/persist` are mounted, it seeds:

| Destination under `/persist`       | Mode | Why                                                                  |
| ---------------------------------- | ---- | -------------------------------------------------------------------- |
| `etc/ssh/ssh_host_ed25519_key`     | 600  | sops-nix decrypts the user passwords with it at first boot           |
| `etc/ssh/ssh_host_ed25519_key.pub` | 644  | public half; sshd and `ssh-to-age` expect it beside the key          |
| `var/lib/sbctl` (empty directory)  | 700  | Secure Boot hosts only: the key bind-mount source must exist at boot |
| `var/lib/nixos` (empty directory)  | 755  | the uid/gid-map bind-mount source must exist at boot                 |

Then it runs `nixos-install --flake .#atlas --no-root-passwd` (as root, with the same caches as `vars.nix.caches`), which substitutes and builds straight into `/mnt/nix/store` on the disk. If that step fails partway, rerun just the `nixos-install` line; what it already fetched stays on the disk. The target stays mounted at `/mnt` when the recipe finishes, so `sudo umount -R /mnt` before rebooting. Secure Boot is on in the atlas aspect from the first generation (`boot.secureBoot`); enforcement must stay off in the BIOS until first-boot key generation and enrollment have finished (section 4).

### 3. Optional: keep alex's uid map, then reboot

OpenSSH is enabled, but **password authentication is off** (`PasswordAuthentication` and `KbdInteractiveAuthentication` are `false` in `modules/system/network/ssh.nix`, and `PermitRootLogin` is `no`). SSH login uses the authorised key already configured for `alex` (the `id_ed25519.pub` in `modules/users/`). A password is still required for console or greetd login, and for `sudo`. Those passwords come from `secrets/atlas.yaml` (`security.sopsPasswords`), decrypted with the host key the recipe just placed.

`storage.impermanence` sets `users.mutableUsers = false`. `/etc/shadow` is wiped at every boot. Do not run `nixos-enter … passwd`: that writes `/etc/shadow` on the install-time `@root`, which the first boot throws away. Do not generate a _new_ host key: it could not decrypt `secrets/atlas.yaml`, and a failed decrypt locks every account.

Nothing else is needed before the first boot. The one optional step: `nixos-install` writes `/var/lib/nixos/uid-map` and `gid-map` on the install-time root, and the persisted copy starts empty. A fresh install gives alex uid 1000 either way, so this only matters if you want the exact install-time maps. To keep them, remount and copy before rebooting:

```sh
sudo nix run --inputs-from . disko#disko -- --mode mount --flake "$(pwd)#atlas"
findmnt -R /mnt   # must show /mnt/persist, /mnt/var/lib/containerd and /mnt/var/lib/docker
sudo cp -a /mnt/var/lib/nixos/. /mnt/persist/var/lib/nixos/

# Confirm the key is the one secrets/atlas.yaml was encrypted to:
just secrets-age-pub /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub   # must equal &atlas
SOPS_AGE_KEY="$(ssh-to-age -private-key -i /mnt/persist/etc/ssh/ssh_host_ed25519_key)" sops -d secrets/atlas.yaml
# must print alex-password and root-password
sudo umount -R /mnt
```

`machine-id`: leave it unset. The first boot writes `uninitialized` and `systemd-machine-id-commit` saves the real id to `/persist`. To pin an id up front instead, run `sudo systemd-machine-id-setup --root /mnt/persist` while `/mnt` is mounted.

Then reboot. Keep the installer USB until Secure Boot is enrolled, enforcement is on, and the checks in the next section have passed.

If you install by hand instead of `just new-host` (disko mount, then `nixos-install`), seed `/mnt/persist` yourself first:

```sh
P=/mnt/persist
sudo install -d -m 0755 $P/etc/ssh
sudo install -m 0600 -o root -g root atlas_host_ed25519     $P/etc/ssh/ssh_host_ed25519_key
sudo install -m 0644 -o root -g root atlas_host_ed25519.pub $P/etc/ssh/ssh_host_ed25519_key.pub
sudo install -d -m 0700 $P/var/lib/sbctl
sudo install -d -m 0755 $P/var/lib/nixos
```

To pre-generate the Secure Boot keys instead of letting first boot do it, run `sudo nix shell nixpkgs#sbctl --command sbctl create-keys` in the installer, copy `/var/lib/sbctl/.` to `$P/var/lib/sbctl/` (mode 700) and, for a hand install, also to `/mnt/var/lib/sbctl` **before** `nixos-install` so lanzaboote signs the first generation. After `just new-host atlas` the first generation stays unsigned until first boot re-signs the ESP; that is fine while enforcement is off.

### 4. First boot

The first boot will probably reboot once on its own. `generate-sb-keys` writes Secure Boot keys into `/var/lib/sbctl` (bind-mounted from `/persist/var/lib/sbctl`), `prepare-sb-auto-enroll` signs the ESP and writes the enrollment files, then the machine reboots. On that next boot, systemd-boot enrolls your keys plus Microsoft's into the firmware (`secure-boot-enroll = force`). Leave enforcement off in the BIOS until you have verified this below.

Log in as `alex` at the console with the password whose hash is `alex-password` in `secrets/atlas.yaml`, or SSH in with the ed25519 key.

Checks on first boot:

1. `sudo -v` works. `id alex` matches the uid of `/home/alex`.
2. `for m in /persist /var/lib/containerd /var/lib/docker /var/lib/nixos; do findmnt "$m" || echo "NOT MOUNTED: $m"; done` (`findmnt` takes one path at a time).
3. `ls -l /etc/machine-id` is a symlink into `/persist`, and `cat /persist/etc/machine-id` is 32 hex characters (`systemctl status systemd-machine-id-commit` should show it ran). If it stays `uninitialized` or changes between boots, boot the installer and pre-create it with `systemd-machine-id-setup --root /mnt/persist`.
4. `ls -l /etc/ssh/ssh_host_ed25519_key*` are symlinks into `/persist`; `systemctl status sshd`. From another machine, `ssh-keygen -R atlas` once, then `ssh atlas`.
5. `sudo mount -o subvolid=5 /dev/disk/by-partlabel/disk-nixos-root /mnt && ls /mnt/old_roots` shows one timestamped directory (the install-time root). Then `sudo umount /mnt`.
6. `systemctl --failed` is empty; `journalctl -b -p warning` has no preservation or tmpfiles errors.
7. `sudo sbctl status` and `sudo sbctl verify`. `ls -ld /persist/var/lib/sbctl` should be mode 0700, and `ls /persist/var/lib/sbctl/keys` should show the key bundle.

Then enable enforcement in the BIOS (the option is often just "Secure Boot: Enabled") and boot again. Confirm:

```sh
bootctl status   # Secure Boot should be enabled
sudo sbctl status
```

Also boot Windows once from the boot menu. If BitLocker asks for the recovery key, enter it; that is expected after the Secure Boot keys change.

If the machine will not boot after enforcement is on, or anything shows an invalid signature, disable enforcement in the BIOS and boot again (the installer USB still works too). Fix or re-enroll keys before turning enforcement back on.

Then, on the machine:

```sh
cd ~/den   # or wherever you cloned the den
just switch
```

Before the second reboot, run `just root-diff`. Everything it lists under `/etc`, `/var/lib` and `/root` disappears at the next boot. Persist what you care about in the owning aspect (`preservation.preserveAt."/persist".directories`), or accept the loss.

To prove persistence, write a couple of test files, reboot, and confirm the ephemeral ones are gone while `/persist` and home survive:

```sh
sudo touch /etc/zz-wipe-test /var/lib/zz-wipe-test /root/zz-wipe-test
sudo touch /persist/zz-keep-test; touch ~/zz-home-test
reboot
# After login: these must be gone
ls /etc/zz-wipe-test /var/lib/zz-wipe-test /root/zz-wipe-test
# These must still be there, and machine-id, host key and `id alex` unchanged
ls /persist/zz-keep-test ~/zz-home-test
sudo rm /persist/zz-keep-test ~/zz-home-test
```

`old_roots` (mount `subvolid=5`) will then hold two roots; only the newest 3 are kept. If a file you needed was on the ephemeral root, copy it out of `old_roots` and add its path to the right aspect.

If login fails, the usual cause is a host key that does not match `&atlas`, or a `secrets/atlas.yaml` that is missing, untracked, or missing `alex-password` / `root-password`. Activation then leaves the password as `!`, which **locks** the account. `boot.initrd.systemd.emergencyAccess` is off, so emergency mode gives no shell either. SSH password login is off; the authorised public key may still work if sshd starts, but `sudo` needs the password. Boot the installer USB, then:

```sh
sudo nix run --inputs-from . disko#disko -- --mode mount --flake "$(pwd)#atlas"
# or, if you only need /persist:
# sudo mkdir -p /mnt/persist
# sudo mount -o subvol=@persist /dev/disk/by-partlabel/disk-nixos-root /mnt/persist

just secrets-age-pub /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub
# must equal &atlas in .sops.yaml
SOPS_AGE_KEY="$(ssh-to-age -private-key -i /mnt/persist/etc/ssh/ssh_host_ed25519_key)" sops -d secrets/atlas.yaml
```

If the key is wrong, copy the pre-generated key into `/mnt/persist/etc/ssh` again (modes 600/644, owner root) as in the hand-install block in section 3, unmount and reboot. If the hashes are wrong, `just secrets-edit atlas`, `git add secrets/atlas.yaml`, and rebuild the target (do not re-run `just new-host` unless you intend to format the disk). `/persist/secrets/*.passwd` is never read: `security.sopsPasswords` is always included.

`just dry-run` previews a rebuild without activating. After this first switch, `nh` is on `PATH` (it lives in the base user profile).

## sops-nix on atlas

`security.sops` and `security.sopsPasswords` are already included through `profiles/host/base.nix`. The age key, host key, `secrets/atlas.yaml` and pre-install checks are in `docs/sops.md`. Option names were checked against [sops-nix](https://github.com/Mic92/sops-nix) at the revision pinned in `flake.lock` (`d5abe5e`).

`neededForUsers = true` decrypts password hashes to `/run/secrets-for-users` **before** NixOS creates users. Those secrets cannot have a non-root owner. Extra secrets (for example an SSH private key so atlas can SSH out as you) should not set `neededForUsers`.

### What is safe to commit

**Safe to commit**

- Encrypted sops YAML (for example `secrets/atlas.yaml`)
- `.sops.yaml` (public age recipients and creation rules)
- SSH _public_ keys and age _public_ recipients (including `modules/users/id_ed25519.pub`)

**Never commit**

- `~/.config/sops/age/keys.txt` (personal age identity)
- `atlas_host_ed25519` (host _private_ key) and `/etc/ssh/ssh_host_ed25519_key`
- SSH private keys in plaintext (`id_ed25519` without `.pub`)
- Password hashes only belong in the _encrypted_ sops file, never in a Nix module or a plaintext YAML

### Later: espanso and Syncthing

Once sops is working, two more secrets already sitting outside the flake are good candidates to move in:

- **Espanso** — `modules/gui/programs/automation/_espanso/_sensitive.yml` is gitignored today. Encrypt it (or the values it holds) into sops and deploy it next to the rest of the espanso config, instead of keeping a plaintext file in the working tree.
- **Syncthing cert and key** — device identity lives in Syncthing's config directory (`cert.pem` and `key.pem`; on Linux usually under `~/.local/state/syncthing` or `~/.config/syncthing`, on macOS under `~/Library/Application Support/Syncthing`). The flake already records atlas's `syncthingId`. Shipping the cert and key via sops lets a rebuilt machine keep that same device identity instead of minting a new one. The wiring is already in `modules/services/syncthing.nix`; it switches on per host once `secrets/syncthing/<host>.yaml` holds that host's `cert` and `key` — steps in `docs/sops.md` (section 5a).

Neither of these should be committed in plaintext.

## Installing midas (ThinkPad X1 Carbon Gen 6)

midas follows the atlas flow above with these differences. It has one NVMe disk and no Windows disk, uses `profiles.hosts.laptop` instead of `server` and `gaming`, and has no Secure Boot (skip section 1b).

Before you start:

1. Boot the installer and run `lsusb | grep -i 06cb`. It should show `06cb:009a`, the reader the `hardware.fingerprint` aspect (python-validity) is built for. If it shows something else, the aspect won't drive it.
2. Run `ls -l /dev/disk/by-id/ | grep nvme`. Put the `nvme-<model>_<serial>` name and its serial in `settings.storage.btrfsLayout` (`disk` and `serial`). Set `ramGiB` to 8 or 16.
3. Compare `nixos-generate-config --show-hardware-config` with `modules/hosts/midas/hardware.nix`.
4. In the BIOS: update through fwupd or Lenovo to at least 1.30, set Config > Power > Sleep State to **Linux** (S3), and set Config > Thunderbolt BIOS Assist Mode to **Enabled**.

Then do section 0 with `midas` in place of `atlas`:

1. `ssh-keygen -t ed25519 -N "" -C root@midas -f ./midas_host_ed25519`.
2. Set `ageKey` in `modules/hosts/midas/default.nix` to the output of `just secrets-age-pub ./midas_host_ed25519.pub`, then run `just write-files` so `.sops.yaml` gains `&midas`.
3. `just secrets-edit midas`, add `alex-password` and `root-password`, then `git add secrets/midas.yaml .sops.yaml modules/hosts/midas modules/profiles/host/laptop.nix`.

midas does not evaluate until `secrets/midas.yaml` exists, because `security.sopsPasswords` reads it. Then run:

```sh
just new-host midas <serial> ./midas_host_ed25519
```

After first boot, enroll a finger. With `python-validity`, the sensor may first need Lenovo's firmware:

```sh
sudo systemctl stop python3-validity
sudo validity-sensors-firmware
sudo systemctl start python3-validity
fprintd-enroll
fprintd-verify
```

The fingerprint works for `sudo` and polkit. It is off for greetd and `login`, so the Noctalia lock screen still asks for the password. Note that python-validity lets anyone at the keyboard enroll a finger without a password.
