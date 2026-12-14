---
name: just
description: Discover, inspect, run, author, and debug justfile recipes. Use when selecting project commands backed by just, even when the user does not explicitly mention just.
---

# Just

## Choose a project command

Prefer an existing recipe that matches the requested operation. Recognize
`j` as the user's interactive Fish abbreviation for `just`. Spell out
`just` in commands and keep interactive examples Fish-compatible.

- `just --list` shows available recipes and their descriptions. Use
  `just --list --list-submodules` to include module recipes.
- `just --show RECIPE` shows the definition. Follow aliases and dependencies
  to understand the full operation. Read imported files, modules and called
  scripts when they determine behavior.
- `just` searches upward from the current directory. Check which justfile
  applies when working in a subdirectory. Recipes normally run from the
  [justfile's directory](https://just.systems/man/en/working-directory.html).
- Check `just --version` and `just --help` when the project's version or
  flags differ from the [manual](https://just.systems/man/en/).

## Inspect before running

Check the default before invoking bare `just`. The first recipe normally
runs unless the justfile selects another default or enables listing.
In the NixOS repo, bare `just` selects `switch`, and `j up` updates the
flake lock and then switches the system. An explanation needs only inspection.

Apply the user's request and repository rules to the full dependency chain.
For example, `flash: build` runs the build before programming hardware.
Choose `just build` for a build request. Check for tests, activation,
profile cleanup, lockfile changes and remote pushes before running a wrapper.

- `just --dump` prints a formatted representation of the justfile.
- `just --evaluate` computes variable values and can execute
  [backtick commands](https://just.systems/man/en/command-evaluation-using-backticks.html).
- `just --dry-run RECIPE` previews recipe commands. Expressions can still
  have side effects. Read the source when execution is restricted.

## Write recipes

Preserve the existing shell, indentation, default behavior and recipe
interfaces. Add recipes only when the task calls for them. Prefer long
CLI options and use `jj` for version control.

For new justfiles, default to strict Bash, even for simple recipes.
Use [`set default-list`](https://just.systems/man/en/the-default-recipe.html)
with just 1.52 or newer. For older versions, put a `default` recipe
running `@just --list` first.

```just
set shell := ["bash", "-eu", "-o", "pipefail", "-c"]
set default-list

configure:
    cmake --preset Debug

# Build the firmware using the Debug preset
build: configure
    cmake --build --preset Debug

# Program the board after a successful build
flash: build
    ./scripts/flash
```

Use the project's actual presets and flashing command. A comment immediately
above a recipe supplies its description in `just --list`.

## Debug shell behavior

Each ordinary recipe line starts a fresh shell. A `cd`, variable assignment
or shell option on one line disappears on the next. Use a shebang recipe
for shared state. The [shell setting](https://just.systems/man/en/shell.html)
controls ordinary lines and backticks. A shebang selects its own interpreter
and must set its own error handling.

In an existing Fish justfile, capture `$pipestatus` immediately after a
pipeline so a successful `tee` cannot hide an upstream failure.

```just
build-log $log:
    #!/usr/bin/env fish
    cmake --build --preset Debug 2>&1 | tee "$log"
    set --local codes $pipestatus
    if test "$codes[1]" -ne 0
        exit "$codes[1]"
    end
    exit "$codes[2]"
```

Raw `{{arg}}` interpolation inserts text into shell source. For a single
path or other user value, export the parameter as above and quote its
expansion. For variadic Bash arguments, use `[positional-arguments]`
and `"$@"` to [preserve argument boundaries](https://just.systems/man/en/avoiding-argument-splitting.html).

When formatting checks are appropriate, `just --fmt --check` reports a
diff without rewriting the file. Check recipe behavior separately when
execution is authorized.
