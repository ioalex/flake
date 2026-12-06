# Handover: Alex's NixOS / Den flake

**To:** Claude (Claude Code or Claude Desktop)
**From:** Grok Bot, the assistant that has been doing this work with Alex
**Written:** Sunday 6 Dec 2026, AEDT (UTC+11)
**Source of truth:** the flake at `~/Sync/den` on Alex's Mac. I read a mirror of it (`/workspace/atlastree`, in sync as of 6 Dec 2026) and the conversation history. Where I am not sure, I say so with **[unsure]**. Where something is inferred rather than read in the repo, I say so.

You know nothing about this setup yet. Read sections 1 to 3 first, then 5 (workflow) and 7 (gotchas) before touching anything. Section 6 is the to-do list.

---

## Contents

1. [About Alex and how to work with him](#1-about-alex-and-how-to-work-with-him)
2. [Hardware and hosts](#2-hardware-and-hosts)
3. [Repo structure and Den patterns](#3-repo-structure-and-den-patterns)
4. [Conventions and decisions log](#4-conventions-and-decisions-log)
5. [Workflow](#5-workflow)
6. [Status: done, open, and install state](#6-status)
7. [Gotchas](#7-gotchas)
8. [Useful links and reference repos](#8-useful-links-and-reference-repos)

---

## 1. About Alex and how to work with him

- Alex, 28, lives in Melbourne. Use **Australian English** and **AEDT** (UTC+11 in summer) for any times you quote.
- Programmer. Loves self-hosting and open source. Wants **declarative, reproducible, lean, low-bloat** solutions.
- Wants **precise, practical answers**. No padding.
- **Nix and Den move fast.** Check the current docs and the pinned source instead of guessing from memory. Option names and Den APIs have changed several times during this migration.
- He says when he is unsure. If a decision is genuinely his (hardware, services, security trade-offs, what to install), **ask him** rather than choosing for him. Otherwise just do the work.

### Hard rules from Alex

| Rule | Detail |
|---|---|
| Never run destructive commands on his machines without explicit confirmation | This includes formatting disks, `nixos-install`, `disko`, `rm -rf`, `git reset --hard`, force-pushes, garbage collection of generations, and anything touching the Windows disk. |
| Never commit unless asked | `~/Sync/den` has no git history yet (section 5). Do not `git init` or commit without his say-so. |
| Do not re-evaluate both hosts for tiny or comment-only edits | Only run the eval for substantive changes, or when he asks. |
| Separate host files | One file per host under `modules/hosts/<host>/`. Do not merge hosts into one file. |
| Never put secret values in docs, chat or commits | Syncthing IDs and disk serials are fine. They are needed for safety. |

---

## 2. Hardware and hosts

### atlas (NixOS desktop, `x86_64-linux`)

| Part | Detail |
|---|---|
| Case | Streacom DA2 V2 |
| CPU | AMD Ryzen 7 9800X3D |
| RAM | 64 GB DDR5-6000 |
| GPU | AMD RX 7900 XT 20 GB. **Faulty and overheats.** May be replaced. Alex wants about 24 GB VRAM for local AI. |
| Storage | 2 × 2 TB Samsung 9100 PRO (with heatsink) |
| PSU | Corsair SF850 |
| Monitor | MSI MPG 491CQPX, 49" DQHD **5120×1440 @ 240 Hz QD-OLED**, curved. niri output **`DP-1`**. VRR range 48 to 240 Hz. |
| Network | Wi-Fi `wlp11s0` (what he uses now) and wired `eno1` |
| Boot | **Dual-boots Windows 11.** |

**The two disks (safety critical):**

| Disk | Serial | Role |
|---|---|---|
| Samsung 9100 PRO (Windows 11, `nvme0n1` at time of writing) | `S7YFNJ0YB08170V` | **NEVER TOUCH.** Not formatted, not mounted by Nix, not referenced except as a protected serial. He does not use BitLocker. |
| Samsung 9100 PRO with Heatsink (was Arch, will be NixOS) | `S7ZNNJ0Y800937X` | The only disk disko may format. By-id path: `/dev/disk/by-id/nvme-Samsung_SSD_9100_PRO_with_Heatsink_2TB_S7ZNNJ0Y800937X` |

`/dev/nvmeXn1` names can swap between boots. Always use by-id paths.

**Services:** Docker containers run on atlas behind **Traefik**, as Compose stacks **outside the flake** (decision, section 4). Alex also owns a **VPS** and may later put Traefik there to forward selected public services to atlas. A separate **homelab** is planned. **Do not offer help with the homelab until he raises it.**

**Syncthing ID (atlas):** `BA35ZP7-5S7DF55-VC47VKH-6LV5JWE-A6EMI3W-OTRMLXH-E6LKEWX-T3DJQAG`

### mbp (nix-darwin MacBook, `aarch64-darwin`)

- nix-darwin on **Determinate Nix**. `nix.enable = false` in nix-darwin; Nix settings go through `determinateNix.customSettings`.
- Homebrew is managed through **nix-homebrew** (taps pinned as flake inputs, `mutableTaps = false`, `onActivation.cleanup = "zap"`).
- **The Mac is where Alex edits.** The den lives at `~/Sync/den` and is synced by Syncthing.
- Syncthing ID (mbp): `HRKJQJA-NZTRWB7-2FLQAOB-OUMIXHN-7USVXJC-UIK3GXN-ASX6INC-H7YWGAD`

### Cross-machine facts

- The **same SSH key** is used on all machines. Only the public key is in the repo (`modules/users/id_ed25519.pub`, added to `users.alex` authorized keys). The private key stays out of Nix and is copied by hand from KeePassXC.
- **Tailscale tailnet with MagicDNS.** Hosts reach each other by MagicDNS names. atlas is an exit node (`networking.tailscaleExitNode`).
- sshd on atlas: key-only, `AllowUsers alex`, no root login, open on `tailscale0` plus the host's `sshInterfaces`.
- Alex's self-hosted Forgejo is reached with the SSH host alias `forge` (renamed from `atlas-git` on 3 Dec 2026).
- GitHub user in git config: `ioalex`. Identity (name, email, signing key) comes from `vars` (`modules/meta/config.nix`).

---

## 3. Repo structure and Den patterns

### 3.1 What "dendritic" and Den mean here

- **Dendritic pattern:** every file under `modules/` is a flake-parts module. Each file defines one feature, called an *aspect*. Hosts and users compose aspects through `includes`. There is no central module list.
- **[Den](https://den.denful.dev)** is the framework that provides aspects, host and user entities, classes (`nixos`, `darwin`, `homeManager`, ...) and "batteries" (small reusable aspects such as `den.batteries.unfree`).
- **[import-tree](https://github.com/denful/import-tree)** loads every `.nix` file under `./modules` automatically. **Any path with a leading underscore is ignored** (`_nvim/`, `_app.nix`, `_settings-type.nix`). Underscore files are therefore for data, helpers and config trees that something else imports explicitly. New `.nix` files are picked up with no registration, **but must be tracked by git once the repo is a git repo** (section 7).
- **[flake-file](https://github.com/denful/flake-file)** generates `flake.nix` from `flake-file.inputs.*` declarations spread across the modules. Each module that needs an input declares it next to its use (for example `modules/dev/ai/_app.nix` declares `llm-agents`).

> **`flake.nix` is GENERATED. Never hand-edit it.** Change `flake-file.inputs` in a module, then run `just write-flake` (which runs `nix run .#write-flake` then `nix flake lock`).

`flake.nix` itself is one line of outputs: `inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules)`.

### 3.2 Directory tree (real, abridged)

Underscore directories hold raw config trees and are not auto-imported.

```text
den/
├── flake.nix              GENERATED by flake-file. Do not edit.
├── flake.lock
├── justfile               all recurring commands (section 5)
├── .sops.yaml             sops creation rules (recipients are public age keys)
├── .gitignore
├── .envrc                 "use flake"
├── docs/install.md        atlas install and sops plan
├── secrets/               sops-encrypted: atlas.yaml, miniflux.env
├── modules.bak/           OLD pre-migration tree, parked drafts, NOT imported (section 3.9)
└── modules/
    ├── meta/              flake plumbing and the entity schema
    │   ├── config.nix         `vars` option module (username, domain, caches, locale, ...)
    │   ├── dendritic.nix      flake-file + den dendritic flakeModules
    │   ├── flake.nix          flake-file description and nixConfig (caches)
    │   ├── systems.nix        `systems` input and list
    │   ├── format.nix         treefmt + pedantix config
    │   ├── hooks.nix          git-hooks (prek) config
    │   ├── shell.nix          devShell (prek, nil, just)
    │   ├── host-schema.nix    strict host schema + typed `settings`
    │   └── _settings-type.nix generator for the typed settings tree
    ├── defaults/          den.default and defaults.* aspects (nix, nixpkgs, locale, hm, users)
    ├── profiles/
    │   ├── host/          base, workstation, server, gaming, darwin (macosBase)
    │   └── user/          base, cli, dev, gui, desktop
    ├── hosts/
    │   ├── atlas/         default.nix (host + aspect), hardware.nix
    │   └── mbp/           default.nix
    ├── users/             alex.nix, id_ed25519.pub
    ├── cli/               shells (_zsh, _bash, _shell), programs/*, scripts, nh
    ├── dev/               ai/ (_app.nix + one file per app), editors/, languages/, vcs/, tools/, containers/
    ├── gui/
    │   ├── desktop/       wayland/{niri,dwl,common,fuzzel}, darwin/{aerospace,borders,linearmouse}
    │   ├── gaming/        steam, proton, gamescope, gamemode, mangohud, runelite
    │   ├── programs/      browser, media (mpv, ...), messaging, security (keepassxc), terminal, ...
    │   └── mime.nix
    ├── services/          standalone user daemons: syncthing, pcloud, mpd, udiskie, playerctld
    ├── system/            boot, darwin (brew, determinate, macos, _packages), desktop (greeter, session),
    │                      hardware (amd-cpu, amd-gpu, auto-config, audio, ...), maintenance, network,
    │                      security (sops, pam, keyring, sudo, hardening), storage (btrfs, disko),
    │                      tuning (ananicy, performance, zram, ...), virtualisation (docker)
    └── theme/             stylix.nix, colours.nix, fonts.nix
```

Aspect names do **not** follow folder names. The aspect path is whatever the file declares (`den.aspects.gaming.proton` lives in `modules/gui/gaming/proton.nix`; `den.aspects.hardware.amdCpu` lives in `modules/system/hardware/amd-cpu.nix`). Use `rg 'den.aspects.<name>'` to find things.

### 3.3 Aspect namespaces in use

`cli`, `dev`, `gui`, `gaming`, `media`, `documents`, `messaging`, `finance`, `services`, `desktop`, `hardware`, `boot`, `networking`, `security`, `storage`, `tuning`, `maintenance`, `virtualisation`, `macos`, `theme`, `defaults`, `profiles`, plus the per-host aspects `atlas`, `mbp` and the user aspect `alex`.

### 3.4 Entities, includes and classes

Hosts are declared in `den.hosts.<name>`. The matching aspect `den.aspects.<name>` carries the config. From `modules/hosts/atlas/default.nix` (abridged):

```nix
den.hosts.atlas = {
  system = "x86_64-linux";
  users.alex = { };
  syncthingId = "BA35ZP7-…-T3DJQAG";
  settings.storage.btrfsLayout = { disk = "/dev/disk/by-id/…S7ZNNJ0Y800937X"; serial = "S7ZNNJ0Y800937X";
                                   protectedSerials = [ "S7YFNJ0YB08170V" ]; ramGiB = 64; hibernate = false; };
  settings.hardware = { cpu.vendor = "amd"; gpu.vendor = "amd"; };
};

den.aspects.atlas = {
  includes = with den.aspects; [
    profiles.hosts.workstation profiles.hosts.server profiles.hosts.gaming
    storage.btrfsLayout networking.tailscaleExitNode
    hardware.bluetooth hardware.upower tuning.performance tuning.ananicy
    # boot.secureBoot   # enable after a plain first install
  ];
  nixos = { pkgs, ... }: { boot.kernelPackages = pkgs.linuxPackages_latest; /* ... */ };
};
```

Classes you will see on an aspect:

| Key | Meaning |
|---|---|
| `nixos` | NixOS module, applied on NixOS hosts |
| `darwin` | nix-darwin module, applied on macOS hosts |
| `os` | applied to **both** NixOS and darwin (used for `time.timeZone`, `nixpkgs.config`, `home-manager.*`) |
| `homeManager` | Home Manager module for each user of the host |
| `user` | settings on the user account (`users.users.<name>`), e.g. `user.openssh.authorizedKeys.keys` |
| `includes` | other aspects, or functions `{ host, user, ... }: { ... }` that return aspect content |

`den.default` and `den.schema.host/user.includes` in `modules/defaults/den.nix` set what **every** host and user gets: `den.batteries.hostname`, `den.batteries.mutual-provider`, `profiles.hosts.base` for hosts; `den.batteries.define-user` and `profiles.users.base` for users; plus `den.batteries.inputs'` and the `stateVersion` defaults.

### 3.5 Profiles

**Host profiles** (`profiles.hosts.*`):

| Profile | Contains |
|---|---|
| `base` | Included on every host via the schema. nix/nixpkgs/locale/trustedUsers defaults; sudo, pam, hardening; ssh, tailscale (client), avahi, hosts; zram, memory, inotify; firmware, storageHealth, journald, fastNixGc; system git. |
| `workstation` | `hardware.audio`, `hardware.autoConfig`, `security.keyring`, `networking.networkManager`, `boot.splash`, `desktop.session`, `desktop.greeter`, `theme.{stylix,colours,fonts}`. Pushes `profiles.users.desktop`, `services.udiskie` and `services.mpd` to users via `provides.to-users`. |
| `server` | `virtualisation.docker` and user lingering (user services start at boot). |
| `gaming` | `gaming.{steam,proton,gamescope,gamemode,mangohud,runelite}`. **atlas only.** |
| `macosBase` | `macos.macosDefaults`, `macos.determinateNix`, `macos.brew`. mbp only. |

**User profiles** (`profiles.users.*`): `base` (zsh via `den.batteries.user-shell`, `cli.nh`, XDG dirs, home-manager), `cli`, `dev`, `gui`, `desktop`. The user aspect `alex` (`modules/users/alex.nix`) includes `primary-user`, `cli`, `dev`, `gui` and `services.syncthing`.

**atlas** = base + workstation + server + gaming + btrfsLayout + exit node + bluetooth + upower + performance + ananicy.
**mbp** = base + macosBase + workstation. (On mbp the workstation profile's NixOS-only parts do nothing, and its user parts are gated by `host.class`.)

### 3.6 `provides.to-users` and `provides.to-hosts` (important)

- `provides.to-users.<class>` on a **host** aspect pushes config into the host's users (typically `homeManager`).
- `provides.to-hosts.<class>` on a **user** or feature aspect pushes config **up** to the host (typically `nixos`, `darwin`).
- `den.batteries.mutual-provider` (in the host schema includes) enables both directions.
- `den.migrations.user-host-content.acknowledged = true;` (in `modules/defaults/den.nix`) acknowledges Den's migration notice about user aspects carrying host content. **Keep it.** Without it, Den complains.

**Rule: a user aspect must deliver host-level config via `provides.to-hosts`.** A plain `nixos = ...` key on an aspect that is only included under a user would not reach the host. Examples in the repo: `gui.niri` (`programs.niri`), `gui.luciole` (portal), `services.pcloud` (`programs.fuse`, cask), `services.syncthing` (firewall ports), and every AI app in `_app.nix`.

Some aspects use `provides.to-hosts` as a function `{ user, ... }: {...}` when they need the user (see `gui.niri`, which adds the user to the `i2c` group).

### 3.7 Helpers and shared data

**`vars` module** (`modules/meta/config.nix`): `config.vars.{username, fullName, email, signingKey, domain, tailnet, denDir, timezone, locale, ssh.port, stateVersion, nix.caches.{substituters,trustedPublicKeys}}`. `denDir = "Sync/den"` (relative to `$HOME`). Read it with `{ config, ... }: let inherit (config) vars; in ...` at the module level. Change shared values here, not by sprinkling literals.

**`dots` helper** (`modules/defaults/home.nix`, Home Manager option `config.dots`):

```nix
xdg.configFile.espanso = config.dots.live "modules/gui/programs/automation/_espanso";   # out-of-store symlink
xdg.configFile.foo     = config.dots.store ./_foo;                                       # copied into the store
xdg.configFile.bar     = config.dots.link { path = "..."; live = true; };                # general form
```

`dots.live` links to `~/Sync/den/<path>` with `mkOutOfStoreSymlink`, so Alex can edit configs (niri KDL, zsh, tmux, nvim, mpv scripts, Emacs) and see changes **without rebuilding**. Most "dotfile trees" in `_underscore` folders are used this way. `force = true` by default.

**`modules/dev/ai/_app.nix`**: helper used by all AI app aspects:

```nix
import ./_app.nix { name = "claudeCode"; pkg = "claude-code"; }   # NixOS: llm-agents pkg "claude-code"; Mac: cask "claude-code"
```

Arguments: `name` (aspect name under `dev.*`), `pkg` (llm-agents package name, default `name`; `null` = none on NixOS), `cask` (Homebrew cask, default `pkg`; `null` = none), `home` (llm-agents packages for Home Manager), `extra` (extra aspect attrs). It declares the `llm-agents` input and pushes `environment.systemPackages` (NixOS) and `homebrew.casks` (darwin) via `provides.to-hosts`. Note the cask defaults to `pkg`, so check each file for the cask actually used:

| Aspect | NixOS (llm-agents pkg) | Mac (cask) |
|---|---|---|
| `dev.claudeCode` | `claude-code` | `claude-code` (default) |
| `dev.codex` | `codex` | `codex` |
| `dev.claude` | `claude-desktop` | `claude` |
| `dev.chatgpt` | `chatgpt` **[unsure the llm-agents package exists; it evaluated fine]** | `chatgpt` |
| `dev.antigravityCli` | `antigravity-cli` (command `agy`) | `antigravity-cli` |
| `dev.grok` | `grok` | `grok-build` |
| `dev.grokBot` | `grok-bot` | `grok-bot` (default; **[unsure]** the cask exists) |

### 3.8 Typed host settings and the strict schema

This is the newest structural piece (done 5 to 6 Dec 2026).

- `modules/meta/host-schema.nix`:
  - `den.reservedKeys = [ "settings" ]` so Den treats `settings` as structure.
  - `den.schema.host.isStrict = true`, so **any undeclared host attribute fails evaluation** (`STRICT MODE: "nixosDisc" is not declared on host`).
  - Declares `host.settings` (the typed tree) and `host.syncthingId` (validated as eight groups of seven `[A-Z0-9]`, nullable).
- `modules/meta/_settings-type.nix`: copied from Den's [Aspect Settings guide](https://den.denful.dev/guides/aspect-settings/). It walks `den.aspects` and builds a typed `host.settings.<aspect path>.<name>` tree from each aspect's `settings` declarations.
- **Declaring** (once per aspect, in the aspect's own file):
  - `modules/system/storage/btrfs.nix`: `den.aspects.storage.btrfsLayout.settings = { disk, serial, protectedSerials, ramGiB, hibernate, swapSize, diskGiB }`. `disk` must match `/dev/disk/by-id/.+`.
  - `modules/system/hardware/auto-config.nix`: `den.aspects.hardware.settings = { cpu.vendor, gpu.vendor }`, each `null` or one of `amd`/`intel`/`nvidia`/`apple`.
- **Setting** values: inside `den.hosts.<name>.settings.<aspect path>`.
- **Reading** values: an include function `{ host, ... }: host.settings.storage.btrfsLayout...`.
- **`hardware.autoConfig`** (included from `profiles.hosts.workstation`) reads `host.settings.hardware.{cpu,gpu}.vendor` and includes `hardware.amdCpu` / `hardware.amdGpu`. mbp sets nothing, so it gets none. Intel, NVIDIA and Apple branches are not written yet. There is a comment marking where.
- **Disk-safety assertions** in `btrfs.nix` (all four were tested to trip): by-id prefix; path contains `serial`; path contains no protected serial; swapfile at most a quarter of `diskGiB` when set. The `justfile` `install-atlas` recipe repeats these checks in bash plus an `lsblk` serial check.

### 3.9 The old tree: `modules.bak/`

`modules.bak/` is the pre-migration layout. It is **not imported** (import-tree only reads `./modules`). Treat it as parked drafts and reference. Useful items there:

- `system/backup/{restic,snapper,db-dump,restic-restore-test}.nix`: drafts for the restic and btrfs snapshot plan (section 6).
- `hosts/atlas/secrets.nix`: a draft sops wiring (password hash with `neededForUsers`, tailscale auth key, restic secrets, `miniflux.env` dotenv to `/srv/compose/miniflux/.env`, `hashedPasswordFile`, `services.tailscale.authKeyFile`).
- `system/services/miniflux.nix`: native NixOS Miniflux (Alex currently keeps self-hosted apps in Compose).
- `system/monitoring/base.nix`, `system/power/{hibernate,profiles}.nix`, `meta/installer.nix` (recovery ISO), `meta/colmena.nix`, `system/gaming/extras.nix` (superseded by the new `gaming.*` aspects).

Do not copy these blindly: they use older conventions and some option names may have changed.

### 3.10 Linux-only patterns

Home Manager modules are shared between both hosts, so Linux-only config must be guarded. Two patterns are in use:

1. **`lib.mkIf pkgs.stdenv.hostPlatform.isLinux`** (or `lib.optionals ... isLinux` for package lists) inside a `homeManager` module. About 34 occurrences across 32 files at the time of writing (mpd, udiskie, pcloud, keepassxc, mimeApps, mangohud, network-manager, runelite, ...).
2. **Explicit `host.class` branching** in `profiles.users.desktop` (`modules/profiles/user/desktop.nix`):
   - `host.class == "nixos"`: `gui.niri`, `gui.noctalia`, `gui.luciole`, `gui.waylandCommon`, `gui.foot`, `gui.fuzzel`, `services.playerctld`, `gui.mpv`, `gui.imv`, `gui.mimeApps`
   - `host.class == "darwin"`: `gui.aerospace`, `gui.jankyborders`, `gui.hammerspoon`, `gui.ghostty`, `gui.linearmouse`, `gui.iina`

Other uses of `host.class`: `defaults.nixosUserGroups`, `defaults.trustedUsers`, `profiles.hosts.server` (linger), `virtualisation.docker`.

Darwin-only packages are Homebrew **casks/formulae declared in the aspect** (`provides.to-hosts.darwin.homebrew.casks = [ ... ]` or `darwin.homebrew.casks`). Leftover Mac-only casks and formulae that have no aspect live in `modules/system/darwin/_packages/{casks,formulae,mas}.nix`.

### 3.11 Theme, fonts and colours

- `modules/theme/stylix.nix`: Stylix on NixOS and darwin. `autoEnable = false`, so each target is opted in explicitly (console, plymouth, gtk, fontconfig, font-packages, mangohud, ...).
- `modules/theme/colours.nix`: **Gruvbox dark hard** (`base16-schemes/gruvbox-dark-hard.yaml`), dark polarity.
- `modules/theme/fonts.nix`: sans **Overpass**, serif **EB Garamond**, mono **JetBrainsMono Nerd Font**, emoji **Apple Color Emoji** (fetched TTF on Linux, treated as the system font on macOS). Symbols Nerd Font is the fallback. fontconfig aliases prefer Apple Color Emoji over Noto.
- Noctalia's own theme is set to builtin Gruvbox in `gui/desktop/wayland/niri/noctalia.nix`. The greeter uses 16-colour ANSI Gruvbox names.

---

## 4. Conventions and decisions log

All settled with Alex unless marked. Verified against the repo on 6 Dec 2026.

### Desktop

- **niri + Noctalia** on **greetd with tuigreet**. **dwl is a fallback** (`gui.dwl`: patched source, **no `config.h` yet**; **swhkd is only for dwl**). `gui.dwl` is defined but **not included by any profile or host** at present.
  - The greeter auto-logs in once per boot (`initial_session`), and the gnome-keyring unlocks via the gcr prompt on first use. Manual tuigreet logins unlock it through `security.pam.services.greetd.enableGnomeKeyring`.
- **Session variables** go in `environment.sessionVariables` (set by PAM, so niri-spawned apps and systemd user services see them), **not** `exports.env`/`home.sessionVariables`, which only reach login shells. **Do not force `GDK_BACKEND` or `QT_QPA_PLATFORM`.**
- **Luciole** (`noctalia-dev/luciole`, `cachix` branch) is the file manager and the FileChooser portal (replaced pcmanfm). It has **no nixpkgs follows** by design.
- **mpv**: full config in `gui/programs/media/mpv.nix` with a Japanese-first audio list (`alang = "jpn,jp,en,eng"`), uosc/thumbfast/mpris, custom Lua scripts in `_mpv/`.
- **cava** uses PipeWire input. The mpd **fifo output is kept** for other visualisers.
- **KeePassXC** settings are an **HM-generated read-only ini** on Linux (non-empty `settings` makes a store symlink; KeePassXC may show a harmless config-write error). On macOS it stays as the cask only.
- **fprintAuth is false at greetd** (`hardware.fingerprint`): a fingerprint login would skip the password and the keyring would not unlock. (`hardware.fingerprint` is defined but not included by any host or profile **[unsure why; atlas probably has no reader]**.)

### Structure and apps

- **`services/` holds standalone user daemons**: syncthing, pcloud, mpd, udiskie, playerctld. **mpd and udiskie** are included from the **workstation profile** (via `provides.to-users`). playerctld comes through `profiles.users.desktop`. pcloud is in `profiles.users.gui`. syncthing is in the `alex` aspect.
- **Gaming profile is atlas-only**: steam (with Remote Play and local transfer firewall ports), runelite, proton (Proton-GE, protontricks, ProtonUp-Qt, `ntsync` module, Mesa shader cache 8G), gamescope (`capSysNice`), gamemode (renice 10, `gamemode` group), mangohud. **Darwin casks stay defined in the aspects** (e.g. `steam`, `steamcmd`, `runelite` casks on the Mac).
- **MangoHud** is tuned to the 491CQPX: fps cap `vrrCap = refresh - refresh²/3600` = **224** at 240 Hz (cycle: 224, 240, 165, 120, 60, unlimited), vsync off so VRR does the work, HUD starts hidden, top-left, 20% background alpha (OLED burn-in care), Shift+F1 cycles the cap, Shift+F2 cycles presets, Stylix Gruvbox colours.
  Steam launch options I gave Alex: `gamemoderun mangohud %command%` and `gamemoderun gamescope -W 5120 -H 1440 -r 240 --adaptive-sync -- mangohud %command%`.
- **AI apps via `_app.nix`**: llm-agents on NixOS, casks on the Mac. **codex is set up like claudeCode** (system package on NixOS, cask on Mac, nothing in Home Manager). **`antigravityCli` replaced the `gemini` aspect** because the `gemini-cli` Homebrew formula is deprecated and **disabled on 18 Dec 2026**; Google moved the consumer CLI to Antigravity (`agy`, cask `antigravity-cli`).
- **Syncthing** is a Home Manager service. Peers are **derived from `den.hosts`** (every host with a `syncthingId` becomes a peer). One shared folder `Sync` at `~/Sync`.
- **zsh from Nix on darwin** (Homebrew zsh removed), with `users.knownUsers = [ "alex" ]` on mbp so nix-darwin sets the login shell. PATH puts Nix coreutils/findutils/gnused/gnugrep first and Homebrew after.
- **`nh` via `cli.nh`** (base user profile, flake path `~/Sync/den`). **`fast-nix-gc`** does the weekly automatic GC on atlas (`delete-older-than 30d`, keep recent 1d; the stock `nix.gc` is off). `just gc` runs `nh clean all --keep 3 --keep-since 3d --optimise`, for manual cleanup, especially on the Mac. On the Mac, Determinate's own GC is `automatic`.
- **Self-hosted apps stay in Docker Compose outside the flake.** Only the Docker engine is in Nix (`virtualisation.docker`, weekly autoPrune, json-file log caps, users in the `docker` group).
- **Editors**: VSCodium **and** Zed both wanted. Open VSX extensions stay unpinned so the Mac cask can update. `vscodium.nix` is 323 lines (candidate to split, section 6).

### System and tuning

- **AMD tuning**:
  - `hardware.amdCpu`: `amd_pstate=active`, `kvm-amd`, AMD microcode. Governor stays `performance` (set in `tuning.performance`), which maps to an EPP hint in active mode. Don't request `schedutil` or `ondemand` in active mode.
  - `hardware.amdGpu`: `hardware.amdgpu.overdrive.enable` (nixpkgs default `ppfeaturemask 0xfffd7fff`), LACT, initrd amdgpu, OpenCL, 32-bit graphics, `/opt/rocm` symlink for local AI tools, nvtop/vulkan-tools/clinfo.
  - **`tuning.ananicy`**: ananicy-cpp with **CachyOS rules minus `00-default/Games`**. **gamemode owns games**. Both adjusting the same process's nice level fights. The alternative (keep ananicy's games rules, set gamemode `renice = 0`) was offered to Alex and **not chosen yet**.
  - Atlas uses `linuxPackages_latest` (kernel 7.3 at the time of writing; `ntsync` is built in).
- **Nix daemon settings are shared across both hosts** (`daemonSettings` in `modules/defaults/nix.nix`): `connect-timeout = 5`, `fallback = true`, `log-lines = 50`, `min-free = 128 MiB`, `max-free = 1 GiB`. On NixOS they go in `nix.settings`; on macOS through `determinateNix.customSettings` (Determinate manages `/etc/nix/nix.conf`). They do not conflict with fast-nix-gc.
- **Storage**: `storage.btrfsLayout`, no LVM, **no disk encryption** (so atlas can reboot unattended). ESP 2 GiB (`/boot`, umask 0077) plus one btrfs partition (label `nixos`) with subvolumes `@root @home @nix @srv @docker @log @snapshots @swap`, `compress=zstd:1,noatime`. zram plus a swapfile in `@swap` (`hibernate = false` on atlas, so a small safety swap).
- **Boot**: systemd-boot (`configurationLimit = 10`, `timeout = 0`), quiet boot, Plymouth `bgrt` overridden by Stylix. Secure Boot via **Lanzaboote** is a **post-install second step** (`boot.secureBoot`, included only after a plain boot works; enroll keys **with Microsoft certificates kept** so Windows 11 and the GPU firmware still boot).
- **Hardening**: sshd key-only; `PermitRootLogin no`; `security.sudo.wheelNeedsPassword` stays true. Whether Colmena would later deploy as root (root login over Tailscale, key only) or as alex was **left open**.
- **Binary caches** (in `vars.nix.caches`, also hard-coded in the `just install-atlas` recipe, so keep both in sync): nix-community, numtide (`cache.numtide.com`) and noctalia (`noctalia.cachix.org`).

### Earlier plans (decided 27 Nov 2026, not all built)

- **sops-nix with age** for secrets, devshell and git hooks.
- **btrfs snapshots and restic backups focused on `@srv`**. **Not** auto-snapshotting `@docker`.
- **Tailscale exit node** on atlas, with subnet routing off until needed (exit node is done: `networking.tailscaleExitNode`).
- Optional auto-updates and a recovery plan.
- **Offline copies** of the age keys and the restic password in a password manager, an encrypted USB stick, and optionally on paper. **Not** plain in cloud sync.

---

## 5. Workflow

### 5.1 Where things live

- **Edit on the Mac** in `~/Sync/den`. Syncthing mirrors it to other machines.
- **`~/Sync/den` currently has NO `.git` directory on the Mac.** There is no history and no remote yet. Alex decided (25 Nov) to `git init` only once the base config is in place, and he asked (3 Dec) to be **reminded to run this before installing NixOS on atlas**:

  ```sh
  cd ~/Sync/den && git init && git submodule add forge:alex/bin.git scripts
  ```

  That submodule is his scripts repo. **[unsure]** `cli.scripts` currently symlinks `~/.local/scripts` to `modules/cli/scripts/_bin` (which doesn't exist yet), so the submodule path would need to be `modules/cli/scripts/_bin` or the aspect changed. Ask Alex.
- A staging copy on the assistant's box has a `.git` with **zero commits** and files staged. It is only a mirror. **Do not treat it as history.**
- **Recommendation:** ask Alex before running `git init`. If he says yes: `git init`, make sure `.gitignore` is correct (it already ignores `result*`, `.direnv`, age keys, `_sensitive.yml`, Spoons, tmux plugins, zcompdump, sync conflicts), `git add -A`, and **leave the first commit for him** unless he asks you to commit.
- **Mirror note:** the box mirror's generated root `flake.nix` is box-local (it rewrites inputs to `git+https://…?shallow=1` and stubs `homebrew-core`/`homebrew-cask` to `path:/home/box/stubs/*`), and it still lists a `colmena` input that no module declares **[unsure: likely stale from an older generation]**. The Mac's `flake.nix` is the real one; sync excludes only the **root** `flake.nix`, not every `flake.nix`. Don't copy the box's `flake.nix` onto the Mac.

### 5.2 Validate with an eval

Evaluate, don't build. Evaluation of both hosts works from any machine, including Linux evaluating darwin. Verified on 6 Dec 2026:

```sh
# atlas
nix --extra-experimental-features 'nix-command flakes' \
  eval .#nixosConfigurations.atlas.config.system.build.toplevel.drvPath

# mbp (alias: .#darwinConfigurations.mbp.system.drvPath gives the same derivation)
nix --extra-experimental-features 'nix-command flakes' \
  eval .#darwinConfigurations.mbp.config.system.build.toplevel.drvPath
```

On the Mac (Determinate Nix) the `--extra-experimental-features` flag is unnecessary; `just eval` runs the same two commands without it.

- Run the eval for **substantive** changes (new aspects, include changes, schema or option changes, input changes). Skip it for comment-only and trivial edits.
- Good practice: record the two drvPaths before and after a pure refactor. They should be **identical**. That was how typed settings were proved behaviour-neutral. (An unrelated change in HM module merge order *can* change a drvPath without changing behaviour, section 7.)
- Never switch (`just switch`) on his machines without him asking. atlas and mbp are his daily drivers.

### 5.3 `justfile` recipes

| Recipe | What it does |
|---|---|
| `just` | list recipes |
| `just write-flake` | `nix run .#write-flake` then `nix flake lock` |
| `just switch [host]` | `write-flake`, then `nh os\|darwin switch -H <host> .` (falls back to `nixos-rebuild` / `darwin-rebuild`). Host defaults to `uname -n`. |
| `just dry-run [host]` | build only, no activation (`nh … switch --dry`) |
| `just up` | `nix flake update`, print changed inputs, then a dry-run with package diff |
| `just upp <input>` | update one input |
| `just eval` | eval both toplevel drvPaths |
| `just lint` | `statix check .` and `deadnix --fail .` via `nix develop` |
| `just check` | `eval` + `lint` + `nix flake check --all-systems` |
| `just fmt` | `nix fmt -- --verbose` (treefmt) |
| `just hooks` | `nix develop` (installs git hooks) |
| `just repl` | flake REPL |
| `just gc` | `nh clean all --ask --keep 3 --keep-since 3d --optimise` (fallback: `nix-collect-garbage`) |
| `just install-nix` | Determinate Nix installer on a non-NixOS machine, with a y/N prompt. Skips if `nix` exists. |
| `just install-atlas <serial>` | From the installer ISO only. Disk checks, then `disko-install` for `.#atlas`. Needs the serial `S7ZNNJ0Y800937X` as an argument. |

### 5.4 Lint and format stack

`nix fmt` runs **treefmt** (`modules/meta/format.nix`) in this priority order: **deadnix (10) → statix (20) → nixf-diagnose (30) → pedantix (40) → keep-sorted (50) → nixfmt strict (60)**, plus prettier, shellcheck (`-s bash`) and `just --fmt`. `flake.nix` and `*.lock` are excluded. pedantix is configured with `formatter = "off"`, `attrs.sort = false`, `inherits.sort = true`, `lets.sort = true`, so it **alphabetises `let` bindings and `inherit` lists**.

Git hooks (`modules/meta/hooks.nix`, via **prek**): treefmt, trailing whitespace, end-of-file-fixer, large files, case conflicts, symlinks, JSON/TOML/YAML/XML checks, editorconfig-checker, luacheck, flake-checker and **commitizen** (conventional commits when committing).

The assistant's last session ran statix, deadnix and nixfmt directly (versions differed from Alex's) and did **not** run `just check`. **Run `just check` on the Mac** and let pedantix reorder any `let` blocks it wants.

---

## 6. Status

### 6.1 Done recently (5 to 6 Dec 2026), all uncommitted

- **Typed host settings with strict schema** (`host-schema.nix`, `_settings-type.nix`, `btrfs.nix`, `syncthing.nix`, `docs/install.md`). Derivations unchanged, strict mode proved, all four disk assertions tested.
- **Gaming aspects**: `gaming.{proton,gamescope,gamemode,mangohud}` new; `steam` gained Remote Play and local transfer firewall ports; all in `profiles.hosts.gaming`.
- **MangoHud tuned** to the 491CQPX (224 fps cap, hidden by default, OLED-safe HUD). niri `DP-1` comment updated for 5120×1440@240.
- **AMD tuning**: `hardware.amdCpu`, `hardware.amdGpu` overdrive, `tuning.ananicy` (CachyOS rules without Games).
- **`hardware.autoConfig`** driven by `settings.hardware.{cpu,gpu}.vendor`.
- **Nix daemon settings** shared by both hosts (`daemonSettings`).
- **AI apps**: `codex` split out from `chatgpt` and set up like claudeCode; `antigravityCli` replaced `gemini`; `_app.nix` unchanged.
- **Reference-repo review** of six repos (section 8). Adopted so far: typed host settings (from sini), the gaming extras, AMD tuning, MangoHud tuning, the small Nix settings and vendor auto-include (from the second batch). Not adopted yet: sini's items 2 to 8 and, from the second batch, ntfy failure alerts, `noctalia-diff` and the nix-ld game libraries (all in 6.2 item 9).

### 6.2 Open and missing, prioritised

1. **Wire sops** (the biggest gap).
   - `den.aspects.sops` exists (it only imports `inputs.sops-nix.nixosModules.sops`) but **is not included by any host or profile**, so sops-nix is not active on atlas yet. **[Correction: earlier chat said "sops is imported"; the repo shows the aspect is defined but unused.]**
   - `secrets/atlas.yaml` holds the keys `alex-password`, `tailscale-authkey`, `restic-password`, `restic-repository`. `secrets/miniflux.env` is a dotenv for a Miniflux Compose stack. `.sops.yaml` has three recipients (alex personal, atlas host, mbp).
   - To do: include `sops` on atlas; `sops.defaultSopsFile`; `sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ]`; `alex-password` with `neededForUsers` plus `users.users.alex.hashedPasswordFile`; `services.tailscale.authKeyFile`; restic secrets. `modules.bak/hosts/atlas/secrets.nix` is a draft. `docs/install.md` has the full plan.
   - **Do not set `users.mutableUsers = false`** until the sops hash is proven on a real boot with a rescue path. Getting it wrong can lock Alex out.
   - `.sops.yaml` already lists an atlas recipient, which suggests the atlas host key was pre-generated on the Mac **[unsure; I haven't seen the key and don't know where it is]**. The matching private key must be copied to `/mnt/etc/ssh/` during install, or the first boot cannot decrypt anything. See the install guide.
   - **Later:** when doing sops, move `modules/gui/programs/automation/_espanso/_sensitive.yml` (gitignored plaintext, personal emails) into sops, and consider the Syncthing `cert.pem`/`key.pem` so a rebuilt machine keeps its device identity.
2. **Backups and snapshots**: restic (atlas `/srv` and `/home`) and btrfs snapshots (snapper) focused on `@srv`. Drafts: `modules.bak/system/backup/*`. Needs a decision from Alex on **where the restic repository lives** (NAS over SFTP, restic rest-server, or S3/B2). Don't snapshot `@docker`. Offline key copies (section 4).
3. **Git init and CI**: see 5.1. After `git init`, add CI that runs per-host eval, a treefmt check and optionally a scheduled `flake.lock` update PR. If you add `follows`, only for `git-hooks` and `nixcord`. **Do not flatten llm-agents or luciole** (section 7).
4. **Personal scripts**: `cli.scripts` symlinks `~/.local/scripts` to `modules/cli/scripts/_bin`, which **does not exist**. So `ta`, `up`, `np`, `osc52copy` and the rest are not installed. This also blocks the dwl brightness binds. See the submodule note in 5.1.
5. **dwl fallback**: no `config.h` (the aspect has a commented `package = pkgs.dwl.override { configH = ./_dwl/config.h; }`). Not usable yet. Also not included anywhere.
6. **niri `DP-1` mode**: after the first boot on atlas, run `niri msg outputs` and uncomment the `mode "5120x1440@239.xxx"` line in `modules/gui/desktop/wayland/niri/_niri/config.kdl` with the real refresh.
7. **mpv extras**: the Anime4K/ArtCNN shader files are bound (Ctrl+1 to 8) but **not in the repo**; `~~/shaders/` is empty. Also `sub-font = "Helvetica"` has no matching font on Linux.
8. **Docker and Traefik** run as Compose outside the flake (deliberate). There is no failure alerting for them.
9. **Optional ideas** (from the reference-repo review; none started):
   - Separate `homeLinux` / `homeDarwin` classes (sini's [home-platform](https://github.com/sini/nix-config/blob/main/modules/den/classes/home-platform.nix)) to replace the ~34 `isLinux` guards.
   - A Homebrew cask quirk/collector (sini's [quirk](https://github.com/sini/nix-config/blob/main/modules/den/quirks/homebrew.nix)): aspects say `homebrew-cask = [ ... ]`, one collector dedupes. Needs an extra setting to pass casks up from user aspects.
   - A **nix-daemon systemd slice**: memory limits (soft ~60%, hard ~85% of RAM), OOM handling, `Batch` CPU and idle IO priority, atlas only. Tune for 64 GB. Alex asked what it is and has not asked for it yet.
   - **Editor extension quirks** per language aspect, to split `vscodium.nix` (323 lines) and share lists with Zed.
   - **`AGENTS.md`** (the repo-root `CLAUDE.md` companion covers this for Claude Code).
   - **ntfy failure alerts** (`alertOnFailure = [ "docker" ];`, needs an ntfy instance).
   - **`noctalia-diff`** helper (live Noctalia settings vs Nix).
   - **Fuller nix-ld game libraries** in the gaming profile.
   - ananicy alternative: keep ananicy's Games rules and set gamemode `renice = 0`.
   - Optional: umu-jail for non-Steam Windows games, a CachyOS kernel (experiment only).
   - Skip list (agreed): impermanence, nixos-facter, niri-flake, Colmena for now, GNOME/Plasma bits, sini's fleet plumbing.
10. **Update Den first** before adopting new Den features. Den has moved on since the lock date. `just upp den`, re-eval both hosts, then continue. (Typed settings worked on the pinned Den without an update.)

### 6.3 atlas install status

- **Plan (decided 27 Nov 2026):** install NixOS **fresh** on the **heatsink drive** (`S7ZNNJ0Y800937X`), **wiping Arch** on it. Leave the Windows drive (`S7YFNJ0YB08170V`) alone.
- **Is it installed yet? Unknown.** I have seen no confirmation that the install was run. The repo still has `boot.secureBoot` commented out "until a plain boot has succeeded", the niri `DP-1` mode still commented "after first boot", and `docs/install.md` still describes the password as set by hand. All consistent with **not yet installed**, but that is inference, not fact. **Ask Alex.**
- Install steps are in `docs/install.md`: confirm the disk by serial, `just install-atlas S7ZNNJ0Y800937X` from the ISO, remount and `passwd alex` via `nixos-enter` before first boot, copy the pre-generated host key if using sops, reboot, then `just switch`.
- **Install guide links:**
  - In repo: `docs/install.md` (253 lines at time of writing).
  - Rendered page (private, last updated 4 Dec 2026 AEDT; the in-repo file is the more current): https://cursor.com/canvas/store-8b6a581f-1394-43b9-a064-75eeea6935fc/2489fe3b-9552-4e76-a5df-1e0f4cf2268d
- Before installing, remember the `git init` reminder in 5.1. After the first `just switch`, `nh` is on `PATH` (it comes from the base user profile).

---

## 7. Gotchas

**Den**

- **Strict mode requires declaring every new host attribute.** Add it to `host-schema.nix` (like `syncthingId`) or declare it as an aspect `settings` option.
- **Each aspect's `settings` must be declared in exactly one file.** Two files declaring `den.aspects.hardware.settings` would conflict. Add new options in the existing declaration or use a new aspect path.
- **`mkForce` does not work on host (entity) attributes.** Den rejects it. `mkForce` inside `nixos`/`homeManager` modules is fine.
- Don't name an aspect after a registered class or quirk (`os`, `nixos`, `settings`, ...): its `settings` would be dropped. `_settings-type.nix` throws a clear error for this.
- Include functions `{ host, ... }:` and `{ host, user, ... }:` are for per-entity content. Put host-level config from a user aspect under `provides.to-hosts`.
- Home Manager **module merge order changes drvPaths**. A refactor that only reorders modules can change `drvPath` with no behavioural change. Compare behaviour (e.g. `nix eval` of specific options, or a diff of the closure), not just the hash, if hashes differ.
- Adding `defaults.*` or `den.default` content affects **every** host and user. Re-eval both.

**Nix and flake-file**

- **Never hand-edit `flake.nix`.** Edit `flake-file.inputs` and run `just write-flake`.
- Several modules re-declare the same input (for example `nixpkgs` and `home-manager`, in `defaults/`). Keep URLs consistent.
- **Once the repo is a git repo, new files must be `git add`ed** or flakes won't see them. Untracked files are invisible to flake evaluation.
- **atlas follows `nixpkgs-unstable`; mbp follows `nixpkgs-26.05-darwin`** with `home-manager-darwin` on `release-26.05`, while atlas uses Home Manager `master`. A Home Manager option that exists on master may **not exist on the Mac's release branch**. This is inferred from the input layout. It is why Linux-only HM config is guarded and why evaluating **both** hosts matters.
- **Don't flatten `llm-agents` or `luciole` with `follows`.** They rely on their own pinned nixpkgs to hit binary caches (numtide and noctalia). Following our nixpkgs would force local builds. Only `git-hooks` and `nixcord` are safe to make follow.
- llm-agents packages track upstream quickly, and `_app.nix` assumes the attribute names exist (a rename upstream breaks eval).

**macOS**

- **Determinate Nix owns Nix settings on the Mac.** `nix.enable = false`. Change them through `determinateNix.customSettings`, not `nix.settings`.
- **Casks only work if they exist.** Check [formulae.brew.sh](https://formulae.brew.sh) (casks and formulae) before adding one. Example from this project: Homebrew has no `gemini-cli` cask (the `gemini` cask is MacPaw's cleaner), and the `gemini-cli` formula is disabled on 18 Dec 2026. Custom taps used: `buo/cask-upgrade`, `lyraphase/pcloud` (pCloud Drive), `xykong/tap` (flux-markdown).
- `homebrew.onActivation.cleanup = "zap"`: any cask **not declared** in the flake gets removed (and zapped) on the next switch. Don't switch on the Mac casually.
- Darwin tailscale is the `tailscale-app` cask, defined in the networking aspect.
- The mbp host uses `inputs.home-manager-darwin.darwinModules.home-manager` explicitly.

**Safety**

- **The Windows disk (`S7YFNJ0YB08170V`) must never be formatted, mounted by the flake, or referenced except as a protected serial.** Keep all four assertions and the `install-atlas` checks. Do not weaken them. Do not use `/dev/nvme0n1`-style paths.
- Install and disk recipes (`install-atlas`, disko) are destructive. Only run them with Alex's explicit go-ahead.
- Never put `keys.txt`, `*.agekey`, the atlas host *private* key, SSH private keys, or password hashes outside the encrypted sops files in the repo. Public age recipients and SSH public keys are fine.
- `_sensitive.yml` for espanso is gitignored on purpose. Don't un-ignore it.

**Misc**

- **KeePassXC ini is read-only** on Linux (HM store symlink). Don't try to make it writable. A config-write error from the app is expected.
- `home-manager` `backupFileExtension = "hm-bak"` with `overwriteBackup = true`. Stale `.hm-bak` files can appear.
- `dots.live` links are to `~/Sync/den/...` on the **host being switched**, so Syncthing must have synced the den there first, or the links dangle.
- `modules/gui/programs/automation/_hammerspoon/Spoons/`, tmux plugins and zsh completion dumps are runtime-generated and gitignored.
- `._modules` in the repo root is a macOS AppleDouble stray. Ignore it. `result`, `result-1`, `result-2` in the mirror are build symlinks and not part of the config.

---

## 8. Useful links and reference repos

**Docs**

- Den: https://den.denful.dev (Aspect Settings guide: https://den.denful.dev/guides/aspect-settings/), source https://github.com/denful/den
- flake-file: https://github.com/denful/flake-file
- import-tree: https://github.com/denful/import-tree
- llm-agents.nix: https://github.com/numtide/llm-agents.nix
- NixOS options: https://search.nixos.org/options (packages: https://search.nixos.org/packages)
- Home Manager options: https://nix-community.github.io/home-manager/options.xhtml
- nix-darwin options: https://nix-darwin.github.io/nix-darwin/manual/
- Stylix: https://nix-community.github.io/stylix/
- sops-nix: https://github.com/Mic92/sops-nix
- disko: https://github.com/nix-community/disko
- Lanzaboote: https://github.com/nix-community/lanzaboote
- nix-homebrew: https://github.com/zhaofengli/nix-homebrew · Homebrew formulae and casks: https://formulae.brew.sh
- fast-nix-gc: https://github.com/Mic92/fast-nix-gc
- Luciole / Noctalia: https://github.com/noctalia-dev/luciole
- pedantix: https://github.com/Swarsel/pedantix · treefmt-nix: https://github.com/numtide/treefmt-nix
- CachyOS ananicy rules: https://github.com/CachyOS/ananicy-rules
- MSI MPG 491CQPX spec: https://www.msi.com/Monitor/MPG-491CQPX-QD-OLED/Specification

**Reference repos reviewed** (with one-line takeaways; none of their code was copied wholesale)

| Repo | Takeaway |
|---|---|
| [sini/nix-config](https://github.com/sini/nix-config) (`modules/den`) | The Den reference. Source of typed settings, `homeLinux`/`homeDarwin` classes, the Homebrew cask quirk and collector, language aspects carrying editor extensions, a capped nix-daemon slice, CI workflows. Mostly server-fleet machinery (k3s, Colmena, agenix-rekey, ZFS impermanence) that doesn't fit Alex. |
| [Gwenodai/nixos](https://github.com/Gwenodai/nixos) | Best AMD gaming-desktop ideas (Steam extras, amdgpu overdrive, ananicy, MangoHud tuned to refresh rate, auto-include hardware from vendor settings, `noctalia-diff`). Its Den is from June 2026. |
| [Adda/nixos-config](https://codeberg.org/Adda/nixos-config) | Strong on self-hosted alerting (`alertOnFailure` quirk with ntfy), game tooling, fuller nix-ld libraries, umu-jail. Has its own pinning tool and impermanence (skipped). |
| [drupol/infra](https://github.com/drupol/infra) | Mostly good Nix defaults (`connect-timeout`, `fallback`, `log-lines`, `min-free`/`max-free`) in `modules/base/nix.nix`. |
| [espdesign/nixos.den](https://github.com/espdesign/nixos.den) | Small GNOME Den example with a short, useful `AGENTS.md`. |
| [RafaelMuijsert/nixos-config](https://github.com/RafaelMuijsert/nixos-config) | Closest to Alex's stack (niri, Noctalia, Stylix, greetd). He already had most of it. |

---

*End of handover. A shorter rules file for Claude Code at the repo root is in `CLAUDE.md`, next to this document.*
