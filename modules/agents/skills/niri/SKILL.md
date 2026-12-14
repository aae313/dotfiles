---
name: niri
description: Configure or troubleshoot the Niri Wayland compositor and its session, edit Niri KDL, or automate Niri through niri msg and socket IPC, including event-driven bars and widgets.
---

# Niri

## Target the right revision

For flake-managed Niri, follow the package selected by the module. In this NixOS repo, `modules/niri/niri.mod.nix` selects `pkgs.niri-unstable`. Check the current pin with `jq --raw-output '.nodes["niri-unstable"].locked.rev' flake.lock`. A rolling input still resolves to a specific commit.

For version-sensitive changes, compare the target with `niri --version` (installed CLI) and, for a live session, `niri msg version` (running compositor). They can differ after an update. Check `niri msg action --help` for CLI support. For KDL and IPC details, consult `docs/wiki/`, `niri-config/src/` and `niri-ipc/src/lib.rs` in the pinned source. Features marked “next release” there can already work on unstable. Check availability before using these examples on stable.

## Choose the relevant guidance

- [Configuration](references/configuration.md) covers KDL merging, bindings, outputs, workspaces, rule timing and startup. Edit the source that owns the setting. Trace includes in order and distinguish generated files, copies and links.
- [Visuals and rules](references/visual-and-rules.md) covers effects, window states, capture privacy, debugging and shaders.
- [IPC](references/ipc.md) covers request discovery, response shapes and state updates. Parse `niri msg --json` or socket JSON and tolerate new fields and variants.
- [Scripting patterns](references/scripting-patterns.md) provides shell and Python examples for automation and listeners.

When validation is permitted, use a matching binary and `niri validate --config PATH` on the complete entry point with its includes. In this repo, Hjem generates `input-output.kdl` for the host and copies `appearance.kdl`. Check that the tree being validated contains the edits. A deployed copy can lag behind the source.
