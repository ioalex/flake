# secrets

sops-encrypted files only. Never commit plaintext, age private keys or host private keys.
Recipients per file are set in `../.sops.yaml`; the NixOS, nix-darwin and Home Manager
defaults are in `modules/system/security/sops.nix`.

| File                    | Read by                                 | Used for                                                        |
| ----------------------- | --------------------------------------- | --------------------------------------------------------------- |
| `alex.yaml`             | alex's age key (Home Manager, any host) | personal and user-level secrets                                 |
| `atlas.yaml`            | alex + atlas host key                   | atlas system secrets, including root-password and alex-password |
| `mbp.yaml`              | alex + mbp host key                     | mbp system secrets                                              |
| `syncthing/<host>.yaml` | alex + that host's key                  | that host's Syncthing cert and key (device identity)            |

Create or edit a file with `just secrets-edit atlas` (see `docs/sops.md`).
Flakes only see git-tracked files: `git add secrets/<file>.yaml` before evaluating or switching.
