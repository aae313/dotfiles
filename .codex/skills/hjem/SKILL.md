---
name: hjem
description: Configure or troubleshoot Hjem on NixOS, including hjem.users files, XDG paths, packages, session variables, and linker or activation failures.
---

# Hjem on NixOS

Trace the affected user's configuration from the host imports to the module
that owns the setting. For option details, examples, or diagnostics, see
[the NixOS reference](references/nixos.md). Prefer the pinned Hjem source
when versions differ. Check `lib.nix` for file semantics,
`modules/common/top-level.nix` for defaults, and `modules/nixos/base.nix`
for activation. The [upstream guide](https://hjem.feel-co.org/) may describe
a different revision.

## Repository conventions

- `modules/home.mod.nix` already imports `inputs.hjem.nixosModules.hjem`
  (also exported as `default`) and loads Hjem Rum through `hjem.extraModules`.
  Check whether a `rum` option already generates the target before defining
  the same file directly.
- Extend the owning `flake.nixosModules` feature in its `*.mod.nix` file.
  Follow `modules/ripgrep.mod.nix` for `inherit (config.local) user;` and
  `hjem.users.${user.name}`. Hjem derives the account and home from NixOS.
- **This repo sets `hjem.clobberByDefault = true`.** Check user and file
  overrides before assuming an unmanaged target is safe. Set per-file
  `clobber = false` when the target must be preserved. Leave global policy
  alone for individual conflicts.

## Managed state

- Use `xdg.{config,data,cache,state}.files` for paths relative to an XDG
  directory and `files` for other home-relative paths.
- For symlinks and copies, choose `text`, `source`, or `generator` with
  `value`. Keep secrets out of store-backed content and generated scripts.
- Hjem forwards `packages` to the NixOS user's packages. For session
  variables, check how the session loads `environment.loadEnv` before
  relying on it.
- Inspect the configured linker before diagnosing activation. When evaluation
  is permitted, select the affected field. Follow repository restrictions on
  tests, builds, activation, and lock files.
