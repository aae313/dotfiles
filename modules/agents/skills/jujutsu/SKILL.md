---
name: jujutsu
description: Work with Jujutsu (jj) repositories, including colocated Git checkouts. Use for inspecting changes, splitting or rewriting commits, managing bookmarks and workspaces, pushing with jj, and recovering from mistakes.
---

# Jujutsu

Use `jj root` to identify a workspace from a subdirectory. A colocated
checkout can have both `.git` and `.jj`. Use jj for repository operations
and respect local restrictions on invoking Git directly.

Examples target jj 0.48. Check `jj version` and the installed command's help
when behavior differs from the [current CLI reference](https://docs.jj-vcs.dev/latest/cli-reference/).
Use `--no-pager` for unattended output and supply messages inline to avoid editors.

## Inspect the working copy

- `@` is this workspace's working-copy commit. Most repository commands
  snapshot edits, including new files selected by `snapshot.auto-track`.
  Inspect `jj status` and `jj diff --git` before editing to distinguish
  existing work. Use `jj file track -- path` for an intended untracked file.
- For a strictly observational history query, use
  `jj log --at-operation=@ --ignore-working-copy`. This omits unsnapshotted
  changes and avoids reconciling concurrent operations.
- Quote [revsets](https://docs.jj-vcs.dev/latest/revsets/) in the shell.
  `jj log --revision 'trunk()..@'` shows ancestors of `@` outside trunk's
  ancestry. `@-` can select multiple parents. `::@` and `@::` include `@`.
- Prefer a change ID across rewrites. A commit ID identifies one exact
  version. If a change has diverged, inspect the versions and select the
  intended commit ID explicitly.

## Preserve unrelated work

Follow the requested commit boundaries. A nonempty `@` alone is no reason
to run `jj new`, change its description, or rewrite its parents.

| Intent | Noninteractive example |
| --- | --- |
| Describe the current change and keep editing it | `jj describe --message 'Fix parsing'` |
| Start an empty child of the current change | `jj new` |
| Commit selected paths in the current change and continue with the rest in a new child | `jj commit --message 'Fix parsing' -- src/parser.rs` |
| Split an existing revision by path | `jj split --revision CHANGE --message 'Fix parsing' -- src/parser.rs` |
| Move a file's changes to a chosen revision, keeping the destination description | `jj squash --from @ --into CHANGE --use-destination-message -- src/parser.rs` |

Replace uppercase placeholders with verified IDs or names. Review the selected
diff first. Path selection includes every edit in the matched files. If hunks
overlap unrelated work, arrange a hunk-level selection before proceeding.
`jj restore` overwrites content and can discard work. Use it only for an
intended restoration.

With a default sequential split, selected changes stay in the first commit
and the remainder keeps the original description in a child. Bookmarks move
to the child with `split` but stay on the first commit with `commit`.
Squash normally abandons an emptied source. Inspect both revisions afterward.

## Rewrites and recovery

- Inspect the graph before rebasing. In jj 0.48, `jj rebase --revision CHANGE --onto BASE`
  moves the selected revision and reconnects its children to its former
  parents. Use `--source` to carry descendants or `--branch` for the whole
  branch relative to the destination. Omitting the selector defaults to
  `--branch @`. Respect immutable revisions.
- Rewrites can rebase descendants and introduce conflicts even on success.
  Review the affected graph, `jj status`, and `jj resolve --list --revision CHANGE`.
  For a text conflict in `@`, reconcile the file contents and inspect the
  resulting diff. Plain `jj resolve` may launch an external tool.
- For recovery, inspect `jj operation log --at-operation=@ --ignore-working-copy`
  and `jj operation show OPERATION`. Confirm the operation and workspace.
  `jj undo` steps backward and `jj redo` steps forward. To reverse a specific
  earlier operation, consider `jj operation revert OPERATION`. Restoring an
  entire [repository state](https://docs.jj-vcs.dev/latest/operation-log/)
  can also drop later work. Local undo cannot retract a remote push.

## Workspaces

Workspaces share history, bookmarks and operations. Each has its own files
and `@`. Check `jj workspace list` before rewriting another workspace's change.

- `jj workspace add --revision @ ../review` creates a fresh child of the
  current snapshot. Later edits are independent. Without an explicit base,
  jj 0.48 uses `revsets.workspace-add`, defaulting to the nearest immutable
  ancestors (`heads(::@ & immutable())`).
- If jj reports a [stale working copy](https://docs.jj-vcs.dev/latest/working-copy/#stale-working-copy),
  run `jj workspace update-stale` in the affected workspace and inspect
  the resulting graph for divergent changes before further rewrites.
- `jj workspace forget NAME` stops tracking the workspace and leaves its
  files on disk. Directory deletion is a separate action.

## Bookmarks and remotes

Inspect `jj bookmark list --all-remotes` and the graph. After a fetch,
review tracking changes and any [bookmark conflicts](https://docs.jj-vcs.dev/latest/bookmarks/#conflicts)
before deciding whether a rebase is appropriate.

For a requested push, verify the remote, bookmark and intended tip. After
`jj commit`, `@` may be an empty child. If a bookmark needs moving, use
`jj bookmark move NAME --to TIP` or create a missing one with
`jj bookmark create NAME --revision TIP`. Unqualified `jj bookmark advance`
can select several bookmarks and its target is configurable.

Preview with `jj git push --remote REMOTE --bookmark NAME --dry-run`.
Both selectors accept patterns. Check the exact matches and outgoing history.
Only publish with explicit authorization and the same selectors. If the
preview is unexpected or the remote moved, stop and inspect before retrying.
