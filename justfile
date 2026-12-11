set shell := ["bash", "-uc"]

host := `uname -n | cut -d. -f1`

# The only disk disko may format. Never the Windows disk.
atlas_serial := "S7ZNNJ0Y800937X"
windows_serial := "S7YFNJ0YB08170V"

# List just recipes
[group("just")]
default:
    @just --list

# Write flake.nix from flake-file, then refresh the lock
[group("nix")]
write-flake:
    nix run .#write-flake
    nix flake lock

# Write generated repo files (.sops.yaml, .editorconfig) from sini/files
[group("nix")]
write-files:
    nix run .#write-files

# Build and activate this machine (override: just switch atlas)
[group("nix")]
switch target=host: write-flake write-files
    just _rebuild switch "{{ target }}"

# Build this configuration without activating (nh shows the package diff)
[group("nix")]
dry-run target=host:
    just _rebuild dry "{{ target }}"

[private]
_rebuild mode target:
    #!/usr/bin/env bash
    set -euo pipefail
    mode="{{ mode }}"
    target="{{ target }}"
    if [[ "$(uname)" == Darwin ]]; then
      app=darwin
    elif [[ -e /etc/NIXOS ]]; then
      app=os
    else
      echo "This flake is switched as a NixOS or nix-darwin module."
      echo "Run this on atlas or mbp, or use: just eval"
      exit 1
    fi
    # Use the installed nh, or run it from nixpkgs on a fresh machine.
    nh=(nh)
    command -v nh >/dev/null || nh=(nix run nixpkgs#nh --)
    # Pass `.` even when NH_FLAKE is set, so this works from the repo.
    if [[ "$mode" == dry ]]; then
      "${nh[@]}" "$app" switch --dry -H "$target" .
    else
      "${nh[@]}" "$app" switch -H "$target" .
    fi

# Update all flake inputs, show what changed, preview the rebuild
[group("nix")]
up: && dry-run
    @cp flake.lock /tmp/flake.lock.before
    nix flake update
    @echo ""
    @echo "=== Updated inputs ==="
    @diff \
        <(jq -r '.nodes | to_entries[] | select(.value.locked.rev != null) | "\(.key) \(.value.locked.rev[0:7])"' /tmp/flake.lock.before | sort) \
        <(jq -r '.nodes | to_entries[] | select(.value.locked.rev != null) | "\(.key) \(.value.locked.rev[0:7])"' flake.lock | sort) \
        | grep '^[<>]' || echo "No inputs changed."
    @rm -f /tmp/flake.lock.before
    @echo ""
    @echo "=== Package diff ==="

# Update one flake input | usage: just upp nixpkgs
[group("nix")]
upp input:
    nix flake update {{ input }}

# Update nightly Neovim (the neovim-nightly-overlay input), then switch to apply it
[group("nix")]
nvim-up:
    nix flake update neovim-nightly-overlay

[group("nix")]
develop:
    nix develop -c true

# Eval both hosts, lint, then evaluate every flake check on all systems (eval only: no Linux builder needed)
[group("nix")]
check: eval lint
    nix flake check --no-build --all-systems

# Lint with statix and deadnix (from the devshell, as the treefmt hooks use them)
[group("nix")]
lint:
    nix develop --command statix check .
    nix develop --command deadnix --fail .

# Auto-fix statix and deadnix findings, then reformat (review with git diff)
[group("nix")]
lint-fix:
    nix develop --command statix fix .
    nix develop --command deadnix --edit .
    nix fmt

# Eval atlas and mbp toplevels (no build)
[group("nix")]
eval:
    nix eval .#nixosConfigurations.atlas.config.system.build.toplevel.drvPath
    nix eval .#darwinConfigurations.mbp.config.system.build.toplevel.drvPath

# Garbage-collect old generations (keep 3, and anything newer than 3 days)
[group("nix")]
gc:
    #!/usr/bin/env bash
    set -euo pipefail
    nh=(nh)
    command -v nh >/dev/null || nh=(nix run nixpkgs#nh --)
    "${nh[@]}" clean all --ask --keep 3 --keep-since 3d --optimise

# Format the tree (treefmt, including just and nix)
[group("nix")]
fmt:
    nix fmt -- --verbose

# Enter the default devShell (git hooks, just, nil)
[group("nix")]
hooks:
    nix develop

# Flake REPL
[group("nix")]
repl:
    nix repl --expr 'builtins.getFlake (toString ./.)'

# List files that live only on the root subvolume (what an ephemeral root drops)
[group("storage")]
root-diff:
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ ! -e /etc/NIXOS ]]; then
      echo "Run this on atlas."
      exit 1
    fi
    # Full list goes to /tmp/root-diff.txt; a per-directory count is printed.
    out=/tmp/root-diff.txt
    # -xdev stays on @root: @home, @nix, @log, @docker, /persist and bind mounts are skipped.
    # NixOS-managed /etc entries link into /etc/static or the store; preserved files link into /persist.
    { sudo find / -xdev \
      \( -path /tmp -o -path /var/tmp -o -path /var/cache -o -path /root/.cache \) -prune -o \
      -type l \( -lname '/etc/static/*' -o -lname '/nix/store/*' -o -lname '/persist/*' \) -prune -o \
      \( -type f -o -type l \) -print 2>/dev/null || true; } | sort >"$out"
    awk -F/ '{ print "/" $2 "/" $3 "/" $4 }' "$out" | sort | uniq -c | sort -rn
    echo ""
    echo "$(wc -l <"$out") paths; full list in $out"

# Create or edit secrets/<name>.yaml (alex, atlas or mbp) | usage: just secrets-edit atlas
[group("secrets")]
secrets-edit name:
    #!/usr/bin/env bash
    set -euo pipefail
    export SOPS_AGE_KEY_FILE="${SOPS_AGE_KEY_FILE:-$HOME/.config/sops/age/keys.txt}"
    sops=(sops)
    command -v sops >/dev/null || sops=(nix run nixpkgs#sops --)
    "${sops[@]}" "secrets/{{ name }}.yaml"

# Re-encrypt every secrets file to the recipients now in .sops.yaml (asks to confirm)
[group("secrets")]
secrets-updatekeys:
    #!/usr/bin/env bash
    set -euo pipefail
    export SOPS_AGE_KEY_FILE="${SOPS_AGE_KEY_FILE:-$HOME/.config/sops/age/keys.txt}"
    sops=(sops)
    command -v sops >/dev/null || sops=(nix run nixpkgs#sops --)
    shopt -s nullglob
    files=(secrets/*.yaml)
    if [[ ${#files[@]} -eq 0 ]]; then
      echo "No secrets/*.yaml files yet."
      exit 0
    fi
    for f in "${files[@]}"; do
      echo "=== $f ==="
      "${sops[@]}" updatekeys "$f"
    done

# Print an age recipient from an SSH public key (default: alex's, from the repo)
[group("secrets")]
secrets-age-pub pubkey="modules/users/id_ed25519.pub":
    #!/usr/bin/env bash
    set -euo pipefail
    s2a=(ssh-to-age)
    command -v ssh-to-age >/dev/null || s2a=(nix run nixpkgs#ssh-to-age --)
    "${s2a[@]}" -i "{{ pubkey }}"

# Write ~/.config/sops/age/keys.txt from your passphrase-protected SSH key (refuses to overwrite)
[group("secrets")]
secrets-init-key ssh_key="~/.ssh/id_ed25519":
    #!/usr/bin/env bash
    set -euo pipefail
    key="${HOME}/.config/sops/age/keys.txt"
    ssh_key="{{ ssh_key }}"
    ssh_key="${ssh_key/#\~/$HOME}"
    if [[ -e "$key" ]]; then
      echo "$key already exists; not overwriting."
      exit 1
    fi
    s2a=(ssh-to-age)
    command -v ssh-to-age >/dev/null || s2a=(nix run nixpkgs#ssh-to-age --)
    read -rsp "Passphrase for $ssh_key (empty if none): " pass
    echo
    install -d -m 0700 "$(dirname "$key")"
    ( umask 077; SSH_TO_AGE_PASSPHRASE="$pass" "${s2a[@]}" -private-key -i "$ssh_key" >"$key" )
    chmod 600 "$key"
    echo "Wrote $key. Public recipient (must match &alex in .sops.yaml):"
    "${s2a[@]}" -i "${ssh_key}.pub"

# Bootstrap Nix on a non-NixOS machine. Skips if nix is already on PATH.
# Runs the Determinate Nix installer (a remote script that uses sudo).
[group("install")]
install-nix:
    #!/usr/bin/env bash
    set -euo pipefail
    if command -v nix >/dev/null; then
      echo "nix is already on PATH ($(command -v nix)); nothing to do."
      exit 0
    fi
    if [[ -e /etc/NIXOS ]]; then
      echo "This is NixOS; use the installer ISO and just install-atlas, not this recipe."
      exit 1
    fi
    echo "This will install Determinate Nix by running a remote script with sudo:"
    echo "  curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install"
    echo ""
    printf "Proceed? [y/N] "
    read -r reply
    case "$reply" in
      y|Y|yes|YES) ;;
      *) echo "Aborted."; exit 1 ;;
    esac
    curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install

# Format and mount the atlas NixOS disk with disko, seed /persist, then nixos-install.
# Run from the installer ISO, from a checkout with secrets/atlas.yaml git-tracked.
# Never touches the Windows disk (serial S7YFNJ0YB08170V). Needs the pre-generated
# atlas host key (see docs/sops.md); it is copied to /persist/etc/ssh after
# formatting and before nixos-install.
# After checking `ls -l /dev/disk/by-id`, run:
# just install-atlas S7ZNNJ0Y800937X ./atlas_host_ed25519
[group("install")]
install-atlas CONFIRM="" HOST_KEY="./atlas_host_ed25519":
    #!/usr/bin/env bash
    set -euo pipefail
    target_serial="{{ atlas_serial }}"
    windows_serial="{{ windows_serial }}"
    device="$(nix eval --raw .#nixosConfigurations.atlas.config.disko.devices.disk.nixos.device)"

    echo "=== Disk check ==="
    echo "Flake target (storage.btrfsLayout): $device"
    echo "Allowed serial:  $target_serial"
    echo "Windows serial:  $windows_serial  (must never appear in the target)"
    echo ""
    echo "Names on this machine:"
    if [[ -d /dev/disk/by-id ]]; then
      ls -l /dev/disk/by-id | grep -E -- "$target_serial|$windows_serial" || true
    else
      echo "(no /dev/disk/by-id; this is not a Linux installer environment)"
    fi
    echo ""

    confirm="{{ CONFIRM }}"
    confirm="${confirm#CONFIRM=}"
    if [[ "$confirm" != "$target_serial" ]]; then
      echo "Refusing: no confirm, or confirm does not match the allowed serial."
      echo "Verify the by-id name above, then run:"
      echo "  just install-atlas $target_serial"
      exit 1
    fi

    if [[ "$device" != *"$target_serial"* ]]; then
      echo "Refusing: flake disk path does not contain $target_serial:"
      echo "  $device"
      exit 1
    fi
    if [[ "$device" == *"$windows_serial"* ]]; then
      echo "Refusing: flake disk path contains the Windows serial."
      exit 1
    fi
    if [[ ! -e "$device" ]]; then
      echo "Refusing: $device does not exist on this machine."
      exit 1
    fi
    if command -v lsblk >/dev/null; then
      serial="$(lsblk -ndo SERIAL "$device" 2>/dev/null | head -1 || true)"
      if [[ -n "$serial" && "$serial" != "$target_serial" ]]; then
        echo "Refusing: lsblk serial is '$serial', expected $target_serial."
        exit 1
      fi
      if [[ -n "$serial" && "$serial" == "$windows_serial" ]]; then
        echo "Refusing: lsblk serial is the Windows disk."
        exit 1
      fi
    fi

    # The host key decrypts secrets/atlas.yaml at first boot. A wrong or missing key
    # locks every account (mutableUsers = false), so check it before formatting.
    host_key="{{ HOST_KEY }}"
    host_key="${host_key#HOST_KEY=}"
    host_key_pub="${host_key}.pub"
    if [[ ! -f "$host_key" || ! -f "$host_key_pub" ]]; then
      echo "Refusing: host key not found: $host_key and $host_key_pub"
      echo "Pre-generate it (docs/sops.md section 2) and pass its path:"
      echo "  ssh-keygen -t ed25519 -N \"\" -C root@atlas -f ./atlas_host_ed25519"
      echo "  just install-atlas $target_serial ./atlas_host_ed25519"
      exit 1
    fi
    tool() { local t="$1"; shift; if command -v "$t" >/dev/null; then "$t" "$@"; else nix run "nixpkgs#$t" -- "$@"; fi; }
    expected_age="$(sed -nE 's/^ *- &atlas +(age1[a-z0-9]+).*/\1/p' .sops.yaml)"
    actual_age="$(tool ssh-to-age -i "$host_key_pub")"
    if [[ -z "$expected_age" || "$actual_age" != "$expected_age" ]]; then
      echo "Refusing: $host_key_pub is age $actual_age, but .sops.yaml &atlas is '$expected_age'."
      exit 1
    fi
    if [[ ! -f secrets/atlas.yaml ]]; then
      echo "Refusing: secrets/atlas.yaml does not exist (just secrets-edit atlas, then git add it)."
      exit 1
    fi
    # sops cannot use an SSH private key for an ssh-to-age recipient; give it the age form.
    host_age_key="$(tool ssh-to-age -private-key -i "$host_key")"
    for name in root-password alex-password; do
      if ! SOPS_AGE_KEY="$host_age_key" tool sops -d --extract "[\"$name\"]" secrets/atlas.yaml >/dev/null; then
        echo "Refusing: the host key cannot decrypt $name from secrets/atlas.yaml."
        exit 1
      fi
    done
    echo "Host key OK: matches &atlas, and decrypts root-password and alex-password."
    echo ""

    # Same caches and keys as vars.nix.caches (modules/meta/config.nix). The outer
    # nix evaluates the flake before the installed system's nix.conf exists, and
    # disko and nixos-install run their own nix builds, so they all get them.
    substituters="https://nix-community.cachix.org https://cache.numtide.com https://noctalia.cachix.org"
    public_keys="nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs= niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="

    # disko and nixos-install evaluate the flake from its /nix/store source path, which
    # newer Nix may not have copied into the store yet ("...-source: No such file").
    # Archive it as root first so that path (and every input) exists.
    nixroot() { sudo env NIX_CONFIG="experimental-features = nix-command flakes" "$@"; }
    nixroot nix flake archive "$(pwd)"

    # Not disko-install: it builds the whole closure in the ISO's RAM-backed store
    # first and runs out of space. Instead format and mount with disko, seed /persist,
    # then nixos-install, which substitutes and builds straight into /mnt/nix/store.
    # Free whatever an earlier failed attempt left in the RAM-backed store.
    sudo nix-store --gc >/dev/null || true

    echo "Formatting $device with disko (destroy, format, mount at /mnt)"
    nixroot nix --accept-flake-config \
      --option extra-substituters "$substituters" \
      --option extra-trusted-public-keys "$public_keys" \
      run --inputs-from . disko#disko -- \
      --mode destroy,format,mount --yes-wipe-all-disks --flake "$(pwd)#atlas"
    for m in /mnt /mnt/boot /mnt/nix /mnt/persist; do
      if ! mountpoint -q "$m"; then
        echo "Refusing to continue: $m is not mounted after disko."
        exit 1
      fi
    done

    # Seed /persist after formatting (formatting would wipe anything placed earlier).
    # The sbctl and nixos directories must exist on first boot, because preservation
    # bind-mounts run before tmpfiles.
    sudo install -d -m 0755 -o root -g root /mnt/persist/etc/ssh /mnt/persist/var/lib/nixos
    sudo install -d -m 0700 -o root -g root /mnt/persist/var/lib/sbctl
    sudo install -m 0600 -o root -g root "$host_key" /mnt/persist/etc/ssh/ssh_host_ed25519_key
    sudo install -m 0644 -o root -g root "$host_key_pub" /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub

    echo "Installing .#atlas into /mnt (safe to rerun this step alone if it fails partway)"
    nixroot nixos-install --flake "$(pwd)#atlas" --no-root-passwd \
      --option extra-substituters "$substituters" \
      --option extra-trusted-public-keys "$public_keys"

    echo ""
    echo "Installed. Host key, /persist/var/lib/sbctl (0700) and /persist/var/lib/nixos are in place."
    echo "Next: docs/install.md section 3 (optional uid-map copy), sudo umount -R /mnt, then reboot."
