# AGENTS.md

## Repo Overview

NixOS + standalone Home Manager flake using the [synix](https://github.com/sid115/nix-core) framework.

- **synix** provides the formatter (`nix fmt`), common NixOS modules, and an extended lib.
- **Two-layer architecture**: system config lives in `hosts/<name>/`, user config in `users/<user>/home/hosts/<name>/`.
- **3 active NixOS hosts**: `naboshi` (workstation), `futro` (homelab), `kitsunebi` (gaming).
- **3 active home-manager configs**: `neo@akiyama`, `neo@kitsunebi`, `susagi@naboshi`.
- Other host directories exist but are disabled/experimental — their NixOS configs are commented out in `flake.nix`.

## Commands

```bash
# Format (via synix formatter — no extra config needed)
nix fmt

# CI parity check (structural validity, not full builds)
nix flake check

# Dev shell (enables flakes, provides home-manager)
nix develop

# NixOS: dry-run build
nixos-rebuild build --flake .#HOST      # HOST = naboshi | futro | kitsunebi

# NixOS: apply (requires root)
sudo nixos-rebuild switch --flake .#HOST

# Home Manager: dry-run build
home-manager build --flake .#USER@HOST  # USER@HOST = neo@akiyama | neo@kitsunebi | susagi@naboshi

# Home Manager: apply
home-manager switch --flake .#USER@HOST
```

## Git Workflow

- `master` — stable branch.
- `client` — integration branch; **starting point for all changes**. Always base feature branches off `client`.
- **Before doing anything**, sync your local copy:
  ```bash
  git fetch --all && git pull origin client
  ```
- Branch naming: `feat/` or `feature/` prefix (e.g. `feature/forgejo-runner-futro`).
- **Never switch branches in the shared checkout** while other agents may be working; switch to a separate worktree instead, one branch per agent:
  ```bash
  git worktree add ../nixos-<agent> -b feature/<agent> origin/client
  ```

## Module Conventions

- **Common NixOS modules** come from `inputs.synix.nixosModules.*` (imported in each host's `default.nix`). Shared local modules live in `modules/nixos/` and are exposed as `outputs.nixosModules.*`.
- **Home modules** live in `modules/home/` and are exposed as `outputs.homeModules.*`.
- **Per-host modules** (hardware, boot, packages, services) are kept inside each `hosts/<name>/` directory.
- **Secrets** are managed via [sops-nix](https://github.com/Mic92/sops-nix). Each host has `hosts/<name>/secrets/secrets.yaml` encrypted with age keys. Home-manager secrets are at `users/susagi/home/secrets/secrets.yaml`.

## Second Brain (Logseq)

- Persönliche Notizen liegen im Graph `~/Documents/logseq` (privates Forgejo-Repo, **nicht** Teil dieses Repos).
- Nach abgeschlossener, wissenswerter Arbeit den Skill `logseq-second-brain` laden: Journal-Eintrag plus passende Projektseite, append-only, deutsch.
- Im Graph niemals Secrets, Keys oder Tokens notieren.

## CRITICAL: Never decrypt SOPS secrets in tool output

**Incident 2026-07-21**: A previous session leaked plaintext secrets into tool output by running `sops --decrypt` without redirecting to `/dev/null` or filtering the output. This resulted in API keys, passwords, and tokens being exposed in the opencode session context and on disk at `~/.local/share/opencode/tool-output/`.

### Rules for handling SOPS secrets

- **NEVER** print decrypted secrets to stdout/stderr via `sops --decrypt`.
- If you need to check whether a key exists, use `sops --extract '["keyname"]' -d <file>` or grep for the key name without decrypting.
- Prefer `sops <file>` (interactive edit) for adding/editing secrets — do not inline secret values in shell commands.
- When unavoidable, pipe output to `/dev/null` or use `--output` to a known-safe location.