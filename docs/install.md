# Installing the den

This is the atlas install and setup guide for this repository. It replaces the short standalone-Nix notes that used to live in `~/Sync/nix/docs/install.org`, and adds the NixOS install flow used by `just install-atlas`.

The `alex` login password is a yescrypt hash in `/persist/secrets/alex.passwd`, written on the installer before the first boot. Do not use `passwd`: `/etc/shadow` lives on the ephemeral root and is wiped at every boot. An optional root console password works the same way (`/persist/secrets/root.passwd`). Automating that hash and the SSH private key with sops-nix is documented later in this file, but is **not** wired up yet.

## Standalone Nix (non-NixOS machines)

Use this on a machine that is not already NixOS — for example a fresh macOS install, or a Linux box you have not rebuilt yet. The recipe is idempotent: it skips if `nix` is already on `PATH`.

```sh
just install-nix
```

That prints the command it is about to run (a remote Determinate Nix installer script, with sudo) and asks for confirmation. The old `~/Sync/nix` guide used the upstream `artifacts.nixos.org/nix-installer`; this den uses Determinate, matching mbp.

After Nix is installed, from a checkout of this repo:

```sh
just write-flake   # generates flake.nix; the Mac checkout does not keep one in git
just switch
```

## Installing atlas (NixOS)

Do this from the NixOS installer ISO, with this repo available (clone or copy it, then `just write-flake` if `flake.nix` is missing). The Windows disk must never be formatted.

`just write-flake` runs `nix run .#write-flake`, which itself needs a `flake.nix`. If the checkout has none, restore `flake.nix` and `flake.lock` (Syncthing versions, Time Machine, or another machine) and then run `just write-flake`. A missing `.sops.yaml` or `secrets/` is fine for the first install: sops is not included on atlas yet.

### 1. Confirm the disk

Atlas may only format the Samsung 9100 PRO whose serial is `S7ZNNJ0Y800937X`. The Windows disk is serial `S7YFNJ0YB08170V` — do not touch it.

```sh
ls -l /dev/disk/by-id/ | grep -E 'S7ZNNJ0Y800937X|S7YFNJ0YB08170V'
```

The flake path is the `nvme-Samsung_…_S7ZNNJ0Y800937X` name (not the `nvme-eui.…` name, and not a `-part*` entry). If the model string differs from `settings.storage.btrfsLayout.disk` in `modules/hosts/atlas/default.nix`, fix it there before proceeding (`serial` and `protectedSerials` sit beside it); evaluation will fail if the serial does not match.

### 2. Format and install

```sh
just install-atlas S7ZNNJ0Y800937X
```

The recipe refuses to run unless that serial is on the command line, matches the flake disk, and is not the Windows serial. It then runs `disko-install` for `.#atlas`.

`disko-install` formats, installs with `--no-root-passwd`, and unmounts the target (its default mount point is `/mnt/disko-install-root`, removed on exit), so nothing is mounted when `just install-atlas` finishes. Remount the installed system, then fill `/mnt/persist` (next section) **before the first boot**:

```sh
sudo nix run --inputs-from . disko#disko -- --mode mount --flake "$(pwd)#atlas"
findmnt -R /mnt   # must show /mnt/persist, /mnt/var/lib/containerd and /mnt/var/lib/docker
```

Leave Secure Boot off for this first install (`boot.secureBoot` stays commented in the atlas aspect until a plain boot has succeeded).

### 3. Fill `/mnt/persist` before the first boot

OpenSSH is enabled, but **password authentication is off** (`PasswordAuthentication` and `KbdInteractiveAuthentication` are `false` in `modules/system/network/ssh.nix`, and `PermitRootLogin` is `no`). SSH login uses the authorised key already configured for `alex` (the `id_ed25519.pub` in `modules/users/`). A password is still required for console or greetd login, and for `sudo`.

`storage.impermanence` sets `users.mutableUsers = false`. `/etc/shadow` is wiped at every boot, so the only source of passwords is the hash files under `/persist/secrets/`. Do not run `nixos-enter … passwd`: that writes `/etc/shadow` on the install-time `@root`, which the first boot throws away.

`hashedPasswordFile` is read at activation. If the file is missing, activation only prints a warning (`warning: password file ‘…’ does not exist`) and the account's password is set to `!`, which **locks** it (password logins fail). For `alex` that is a lockout, so `alex.passwd` is required. For `root` it is optional: skipping `/persist/secrets/root.passwd` leaves root locked, the same as not setting a root password. SSH root login stays off either way. Never type a hash anywhere else, and never commit it.

While `/mnt` is still mounted from the previous section:

```sh
P=/mnt/persist

# SSH host key (the machine's identity; separate from your user key). Pre-generate
# it into /persist, because /etc/ssh/ssh_host_ed25519_key is a symlink there.
sudo install -d -m 0755 $P/etc/ssh
sudo ssh-keygen -t ed25519 -N "" -C root@atlas -f $P/etc/ssh/ssh_host_ed25519_key
sudo chmod 600 $P/etc/ssh/ssh_host_ed25519_key
sudo chmod 644 $P/etc/ssh/ssh_host_ed25519_key.pub
sudo chown root:root $P/etc/ssh/ssh_host_ed25519_key $P/etc/ssh/ssh_host_ed25519_key.pub

# Required: console / greetd / sudo for alex (prompts twice)
sudo install -d -m 0700 -o root -g root $P/secrets
( umask 077; nix shell nixpkgs#mkpasswd -c mkpasswd -m yescrypt | sudo tee $P/secrets/alex.passwd >/dev/null )
sudo chown root:root $P/secrets/alex.passwd
sudo chmod 0600 $P/secrets/alex.passwd
sudo head -c 3 $P/secrets/alex.passwd; echo   # must print $y$

# Optional: root console / su password (use a different password).
# If you skip this file, activation warns and root stays locked (`!` in /etc/shadow).
( umask 077; nix shell nixpkgs#mkpasswd -c mkpasswd -m yescrypt | sudo tee $P/secrets/root.passwd >/dev/null )
sudo chown root:root $P/secrets/root.passwd
sudo chmod 0600 $P/secrets/root.passwd

# machine-id: leave this unset. The first boot writes "uninitialized" and
# systemd-machine-id-commit saves the real id to /persist.
# To pin an id up front instead:
#   sudo systemd-machine-id-setup --root $P && cat $P/etc/machine-id

# Keep alex's uid consistent with /home (copy after nixos-install has run)
sudo install -d -m 0755 $P/var/lib/nixos
sudo cp -a /mnt/var/lib/nixos/. $P/var/lib/nixos/
```

If you already have a pre-generated `atlas_host_ed25519` (the key `.sops.yaml` will list as atlas's recipient), copy that into `$P/etc/ssh/` instead of generating a new one; see "Install step: copy the pre-generated host key" below. Then `sudo umount -R /mnt` and reboot. Keep the installer USB until the second-boot check in the next section has passed.

### 4. First boot

Log in as `alex` at the console with the password whose hash you wrote to `/persist/secrets/alex.passwd`, or SSH in with the ed25519 key.

Checks on first boot:

1. `sudo -v` works. `id alex` matches the uid of `/home/alex`.
2. `findmnt /persist /var/lib/containerd /var/lib/docker /var/lib/nixos`.
3. `ls -l /etc/machine-id` is a symlink into `/persist`, and `cat /persist/etc/machine-id` is 32 hex characters (`systemctl status systemd-machine-id-commit` should show it ran). If it stays `uninitialized` or changes between boots, boot the installer and pre-create it with `systemd-machine-id-setup --root /mnt/persist`.
4. `ls -l /etc/ssh/ssh_host_ed25519_key*` are symlinks into `/persist`; `systemctl status sshd`. From another machine, `ssh-keygen -R atlas` once, then `ssh atlas`.
5. `sudo mount -o subvolid=5 /dev/disk/by-partlabel/disk-nixos-root /mnt && ls /mnt/old_roots` shows one timestamped directory (the install-time root). Then `sudo umount /mnt`.
6. `systemctl --failed` is empty; `journalctl -b -p warning` has no preservation or tmpfiles errors.

Then, on the machine:

```sh
cd ~/Sync/den   # or wherever you cloned the den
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

If login fails, the usual cause is a missing, empty, mistyped or wrong-mode `/persist/secrets/alex.passwd` (activation warned and locked the account). Root is locked unless you created `root.passwd`, and `boot.initrd.systemd.emergencyAccess` is off, so emergency mode gives no shell either. Boot the installer USB, then:

```sh
sudo mkdir -p /mnt/persist
sudo mount -o subvol=@persist /dev/disk/by-partlabel/disk-nixos-root /mnt/persist
# rewrite the hash as in section 3, then:
sudo chown root:root /mnt/persist/secrets/alex.passwd
sudo chmod 600 /mnt/persist/secrets/alex.passwd
sudo umount /mnt/persist
reboot
```

With a root hash file you can also log in as root on a tty (Ctrl-Alt-F2), or `su -` after SSH as alex, and rewrite `/persist/secrets/alex.passwd` there.

`just dry-run` previews a rebuild without activating. After this first switch, `nh` is on `PATH` (it lives in the base user profile).

## Automating the password and SSH private keys with sops-nix (later)

This section is a plan, not something to apply on the first install. The flake already has a `sops-nix` input and `den.aspects.sops` (which only imports the NixOS module). Nothing here encrypts the login password yet; keep the persisted hash in `/persist/secrets/alex.passwd` until you have tested decryption on atlas.

Option names below were checked against [sops-nix](https://github.com/Mic92/sops-nix) at the revision pinned in `flake.lock` (`d5abe5e`), including the Home Manager module.

### Personal age key

Create a **separate** age identity for yourself, and keep it off the repo:

```sh
mkdir -p ~/.config/sops/age
age-keygen -o ~/.config/sops/age/keys.txt
# print the public recipient (age1…) and add it to .sops.yaml
```

Back up `~/.config/sops/age/keys.txt` in KeePassXC (and only there, plus this file on disk). The den `.gitignore` already ignores `keys.txt` and `*.agekey`.

**Separate age key vs `ssh-to-age` of your SSH key.** You *can* convert your ed25519 SSH key with `ssh-to-age` and use that as the personal recipient, so one key opens both SSH and secrets. The trade-off: a compromised SSH private key then also decrypts every sops file it is a recipient of, and you cannot rotate the age identity without rotating SSH. A dedicated age key (recommended) is a second secret to back up, but SSH and secrets can be rotated independently, and you do not have to keep the SSH key unencrypted for sops to use it. If you do use `ssh-to-age`, the key must have **no passphrase**, because sops-nix cannot prompt for one at boot.

### Pre-generate atlas's host key on mbp

Atlas will decrypt its secrets with its SSH host key. Generate that keypair on mbp *before* the machine exists, then convert the public half to an age recipient:

```sh
ssh-keygen -t ed25519 -N "" -f ./atlas_host_ed25519 -C root@atlas
ssh-to-age < atlas_host_ed25519.pub
# → age1…  (this is atlas's recipient; safe to put in .sops.yaml)
```

Keep `atlas_host_ed25519` out of git (the private host key). The `.pub` and the `age1…` recipient are safe to commit.

### `.sops.yaml`

At the repo root, creation rules should encrypt each file to the keys that need to read it. A typical shape:

```yaml
keys:
  - &alex age1…   # from ~/.config/sops/age/keys.txt
  - &atlas age1…  # from ssh-to-age < atlas_host_ed25519.pub
creation_rules:
  - path_regex: secrets/alex\.yaml$
    key_groups:
      - age:
          - *alex
  - path_regex: secrets/atlas\.yaml$
    key_groups:
      - age:
          - *alex
          - *atlas
```

`secrets/alex.yaml` is only for you (for example to edit on mbp). `secrets/atlas.yaml` must be readable by both you (to edit) and atlas (to decrypt at boot). You can add an mbp recipient later if you want a second machine to edit atlas secrets without the personal key; it is not required.

### Password hash and `sops secrets/atlas.yaml`

Store a **hash**, never the plaintext password. On Linux, or from any machine via Nix:

```sh
nix shell nixpkgs#mkpasswd --command mkpasswd -m yescrypt
```

On macOS, `openssl passwd -6` also works (SHA-512 crypt). Prefer yescrypt via `mkpasswd` when you can; both are accepted by pam on NixOS.

Then:

```sh
mkdir -p secrets
sops secrets/atlas.yaml
```

Put the hash under a key such as:

```yaml
alex-password: $y$j9T$…
```

### sops-nix on atlas (NixOS)

Include `den.aspects.sops` on the atlas host (the aspect already imports `inputs.sops-nix.nixosModules.sops`), then configure secrets. A sketch, matching current option names:

```nix
{
  den.aspects.atlas.nixos =
    { config, ... }:
    {
      sops.defaultSopsFile = ../../../secrets/atlas.yaml;
      # Already set by storage.impermanence when the sops module is loaded:
      sops.age.sshKeyPaths = [ "/persist/etc/ssh/ssh_host_ed25519_key" ];

      sops.secrets."alex-password".neededForUsers = true;

      # Replaces the /persist/secrets/alex.passwd default (lib.mkDefault).
      # Only after a login with the sops hash works; keep the installer USB until then.
      # users.mutableUsers is already false (set by storage.impermanence).
      users.users.alex.hashedPasswordFile = config.sops.secrets."alex-password".path;
    };
}
```

`neededForUsers = true` decrypts the secret to `/run/secrets-for-users` **before** NixOS creates users, which is required for `hashedPasswordFile`. Those secrets cannot have a non-root owner.

**`users.mutableUsers` caveat.** `storage.impermanence` already sets `mutableUsers = false`, because `/etc/shadow` is wiped at boot. The persisted hash (`/persist/secrets/alex.passwd`) is a `lib.mkDefault`, so the sops assignment above can replace it. Do that only after you have logged in once with the sops-managed hash, or a failed decrypt plus an immutable user is a lockout. Keep the installer USB (and the optional root hash file) until then.

### Deploying the SSH private key

The authorised *public* key is already in the flake. The matching private key can be deployed from sops so atlas can SSH out as you.

On NixOS (system module), `owner`, `mode`, and `path` are all valid:

```nix
sops.secrets."ssh/id_ed25519" = {
  owner = "alex";
  mode = "0600";
  path = "/home/alex/.ssh/id_ed25519";
};
```

Do **not** set `neededForUsers` on this secret: you want it owned by `alex`, and early user-creation secrets cannot take a non-root owner.

On mbp, macOS owns the login password — do not manage it with sops. Use the Home Manager module and your personal age key only:

```nix
{
  imports = [ inputs.sops-nix.homeManagerModules.sops ];

  sops = {
    defaultSopsFile = ../../../secrets/alex.yaml; # or another file only *alex can read
    age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt"; # no passphrase
    secrets."ssh/id_ed25519" = {
      path = "${config.home.homeDirectory}/.ssh/id_ed25519";
      mode = "0600";
    };
  };
}
```

The HM module has no `owner` option (it always runs as you). On Linux it uses a systemd user service (`sops-nix.service`); on Darwin it installs a LaunchAgent (`launchd.agents.sops-nix`) and reloads it during Home Manager activation. The age key file must already exist at login; `age.keyFile` is a runtime path and must not be a Nix store path. Secrets are staged under `$XDG_RUNTIME_DIR/secrets.d` (or `DARWIN_USER_TEMP_DIR` on macOS) and symlinked into `~/.config/sops-nix/secrets`, with `path` adding an extra symlink to `~/.ssh/id_ed25519`.

### Install step: copy the pre-generated host key

`just install-atlas` / `disko-install` will otherwise generate a *new* host key, which cannot decrypt secrets encrypted to the key you made on mbp. After the target is remounted at `/mnt` (step 2), copy the key into `/mnt/persist/etc/ssh` **before the first boot** (this is the same copy as in step 3, using the sops-listed key instead of generating a new one):

```sh
# atlas has impermanence on: the key lives in /persist, not in /etc of the install-time root
sudo install -d -m 755 /mnt/persist/etc/ssh
sudo cp atlas_host_ed25519     /mnt/persist/etc/ssh/ssh_host_ed25519_key
sudo cp atlas_host_ed25519.pub /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub
sudo chmod 600 /mnt/persist/etc/ssh/ssh_host_ed25519_key
sudo chmod 644 /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub
```

The private file must be mode `600`, the public file `644`. If you overwrite after `nixos-install`, do it before rebooting so the first boot already has the matching key. `/persist` is already `neededForBoot`, and when the sops module is loaded `sops.age.sshKeyPaths` already points at `/persist/etc/ssh/ssh_host_ed25519_key`, so `neededForUsers` can decrypt at boot.

### What is safe to commit

**Safe to commit**

- Encrypted sops YAML (for example `secrets/atlas.yaml`)
- `.sops.yaml` (public age recipients and creation rules)
- SSH *public* keys and age *public* recipients (including `modules/users/id_ed25519.pub`)

**Never commit**

- `~/.config/sops/age/keys.txt` (personal age identity)
- `atlas_host_ed25519` (host *private* key) and `/etc/ssh/ssh_host_ed25519_key`
- SSH private keys in plaintext (`id_ed25519` without `.pub`)
- Password hashes only belong in the *encrypted* sops file, never in a Nix module or a plaintext YAML

### Later: espanso and Syncthing

Once sops is working, two more secrets already sitting outside the flake are good candidates to move in:

- **Espanso** — `modules/gui/programs/automation/_espanso/_sensitive.yml` is gitignored today. Encrypt it (or the values it holds) into sops and deploy it next to the rest of the espanso config, instead of keeping a plaintext file in the working tree.
- **Syncthing cert and key** — device identity lives in Syncthing's config directory (`cert.pem` and `key.pem`; on Linux usually under `~/.local/state/syncthing` or `~/.config/syncthing`, on macOS under `~/Library/Application Support/Syncthing`). The flake already records atlas's `syncthingId`. Shipping the cert and key via sops lets a rebuilt machine keep that same device identity instead of minting a new one.

Neither of these should be committed in plaintext.
