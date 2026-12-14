# Niri Scripting Patterns

## POSIX Shell Scripts

Prefer `niri msg --json` plus `jq`:

```sh
focused_title=$(niri msg --json focused-window | jq --raw-output '.title // empty')
focused_output=$(niri msg --json focused-output | jq --exit-status --raw-output '.name') || exit 1
```

Use `set -eu` for small scripts when practical, but be careful with commands that intentionally return no object. For optional values, use `// empty` or explicit null checks.

For commands bound in Niri config:

- Use `spawn "program" "arg"` when no shell is needed.
- Use `spawn-sh "pipeline | command"` when the script needs shell expansion, pipes, substitutions, or multiple commands.
- For Fish-specific logic, write `spawn "fish" "-c" "..."`; `spawn-sh` always uses `sh`.

## Direct Socket Clients

Use direct IPC when a script would otherwise call `niri msg` repeatedly or needs event-stream efficiency. See [IPC](ipc.md) for wire shapes. This one-shot helper returns the tagged response inside `Ok`.

```python
import json
import os
import socket

def request(payload):
    path = os.environ["NIRI_SOCKET"]
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as sock:
        sock.connect(path)
        sock.sendall(json.dumps(payload).encode() + b"\n")
        with sock.makefile("rb") as stream:
            data = json.loads(stream.readline())
    if "Err" in data:
        raise RuntimeError(data["Err"])
    return data["Ok"]

focused = request("FocusedWindow")["FocusedWindow"]  # May be None
```

Event-stream skeleton:

```python
import json
import os
import socket

path = os.environ["NIRI_SOCKET"]
with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as sock:
    sock.connect(path)
    sock.sendall(json.dumps("EventStream").encode() + b"\n")
    with sock.makefile("rb") as stream:
        reply = json.loads(stream.readline())
        if reply != {"Ok": "Handled"}:
            raise RuntimeError(reply)
        for line in stream:
            event = json.loads(line)
            # Apply known events to local state.
```

Reconnect with backoff if the IPC socket disappears. Niri may restart and provide a new `$NIRI_SOCKET` only to processes launched in the new environment; long-running user services may need a wrapper that discovers the socket from the session environment.

## Common Automations

Mirror the focused output using the checked value from the shell example above.

```sh
wl-mirror "$focused_output"
```

Theme transition:

```sh
niri msg action do-screen-transition --delay-ms 100
dconf write /org/gnome/desktop/interface/color-scheme '"prefer-dark"'
```

Move floating window precisely:

```sh
niri msg action move-floating-window --x 100 --y 200
```
