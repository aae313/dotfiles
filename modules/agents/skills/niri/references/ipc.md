# Niri IPC Reference

## Preferred Interfaces

Use `niri msg --json` for shell scripts and quick tools. It returns stable JSON intended for machines:

```sh
niri msg --json outputs
niri msg --json windows
niri msg --json focused-window
niri msg --json event-stream
```

Do not parse formatted output without `--json`; it is explicitly not stable.

## Discovering Wire Shapes

On builds with `--print-request`, inspect serialization without sending anything, even for actions. In contrast, `raw-request` reads one JSON line from stdin and **executes** the request.

```sh
niri msg --print-request action focus-workspace 2
printf '%s\n' '"FocusedWindow"' | niri msg raw-request
```

For direct IPC, connect to the Unix socket at `$NIRI_SOCKET`. Send a newline-terminated JSON request and read one reply line. Distinguish the three response shapes when no window has focus.

| Interface | Result |
| --- | --- |
| `niri msg --json focused-window` | `null` |
| `niri msg raw-request` with `"FocusedWindow"` | `{"FocusedWindow":null}` |
| Direct socket | `{"Ok":{"FocusedWindow":null}}` or an `{"Err":"…"}` on failure |

For generated Rust docs, see:

- https://niri-wm.github.io/niri/niri_ipc/
- https://niri-wm.github.io/niri/niri_ipc/enum.Request.html
- https://niri-wm.github.io/niri/niri_ipc/enum.Event.html
- https://niri-wm.github.io/niri/niri_ipc/enum.Action.html

## Compatibility Rules

Niri JSON should remain stable for existing fields and enum variants: existing names should not be renamed and non-optional existing fields should not be removed. New fields and variants may be added. Scripts should ignore unknown fields and handle unknown event/request/action variants gracefully.

The `niri-ipc` Rust crate follows the Niri version rather than independent semver stability. Pin it to the same Niri version when writing Rust clients.

If `niri msg` starts failing after an upgrade, ensure the compositor itself was restarted. A newer `niri msg` talking to an older running compositor can produce parse errors.

## Event Stream

`niri msg --json event-stream` opens a long-running connection and emits JSON events until closed. Use it for bars, indicators, automation daemons, and scripts that need immediate updates without polling.

For direct IPC, send `"EventStream"` and check the first reply for `{"Ok":"Handled"}` or an error. Read subsequent lines as unwrapped events on that same buffered reader. The standard CLI event stream consumes the acknowledgment for you. Use a separate connection for queries and actions.

Initial events populate the state covered by the stream. `WindowsChanged`, `WorkspacesChanged` and `CastsChanged` replace their respective collections, including after initialization. Apply incremental events in order. The first `ConfigLoaded.failed` reports the last load attempt, so it need not indicate a fresh reload.

Some updates are not perfectly atomic. A window update may temporarily refer to a workspace that has already been removed if events arrive in that order. Write consumers to tolerate missing referenced objects briefly.

When writing event consumers:

- Treat each line as one JSON event.
- Key windows and workspaces by ID. Query `niri msg --json outputs` separately for connector details. The stream has no output inventory event.
- Remove deleted objects on the corresponding change events.
- Re-render derived UI after each relevant update.
- Ignore unknown fields and variants.
- Reconnect if the socket closes because the compositor restarted.

## Security and Sandboxing

Anything with access to `$NIRI_SOCKET` can spawn Wayland clients and therefore has broad control over the trusted desktop session. Do not expose the IPC socket to untrusted sandboxes. A proper sandbox must remove Niri IPC, restrict D-Bus host access, and use a filtered Wayland socket.

## Actions Through IPC

Prefer action invocations for scripts that mutate compositor state:

```sh
niri msg action do-screen-transition
niri msg action do-screen-transition --delay-ms 100
niri msg action focus-workspace 2
niri msg action set-dynamic-cast-window --id "$window_id"
niri msg action clear-dynamic-cast-target
```

Use JSON queries to discover IDs before calling ID-based actions:

```sh
window_id=$(niri msg --json pick-window | jq --exit-status '.id') || exit 1
niri msg action set-dynamic-cast-window --id "$window_id"
```
