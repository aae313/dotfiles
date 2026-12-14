# Niri Configuration Reference

## Config Loading and Validation

Niri loads configuration from `$XDG_CONFIG_HOME/niri/config.kdl` or `~/.config/niri/config.kdl`, falling back to `/etc/niri/config.kdl`. `$NIRI_CONFIG` overrides the default path unless it is empty; `niri --config` takes precedence over `$NIRI_CONFIG`.

Configs are live-reloaded. Use `niri validate` after edits to catch parse errors before relying on reload behavior. If a task changes the active config path, Niri 26.04 and newer can load it through IPC with `niri msg action load-config-file --path <path-to-config.kdl>`.

## KDL and Includes

- Flags are enabled by writing the flag and disabled by omitting it, commenting it, or, for most merge contexts, writing `false`.
- Most singleton sections cannot be repeated in one config file.
- `binds {}` is not filled with defaults if omitted.
- `include "file.kdl"` works only at the top level. Relative paths are relative to the current file. Absolute paths work. `~/...` works since 26.04.
- Includes are positional. Later settings can override earlier included settings.
- Most singleton sections merge across includes, so an included `layout { border { active-color "green" } }` can combine with later `layout { gaps 8 }`.
- Multipart sections such as `window-rule`, `layer-rule`, `output`, and `workspace` are inserted as entries, not merged.
- `binds` from later sections override earlier binds with the same key.
- Non-merging subsections include `struts`, `preset-column-widths`, individual animation subsections, and pointing device sections.
- In included files, `layout { border {} }` does not enable borders; include `on` explicitly.

## Binds, Spawn, and Actions

Key binds live in `binds {}` and use modifiers joined by `+` plus an XKB key name. `Mod` defaults to `Super` on a TTY and `Alt` when nested; it can be customized in `input`.

On unstable with press/release support, use a release-only bind for tapping a modifier by itself. Pressing another key or mouse button while holding it cancels that tap. A press bind on the modifier can interfere with other shortcuts.

```kdl
binds {
    Mod { release { toggle-overview; } }
}
```

For push-to-talk, pair `press {}` and `release {}` in one bind. Once press runs, release is guaranteed even if keys come up in a different order. Paired binds default to no repeat. Generic modifier combinations such as `Alt+Shift` accept either press order, while `Ctrl+Shift_L` requires the left Shift last.

`spawn` does not use a shell. Split argv explicitly:

```kdl
binds {
    Mod+T { spawn "alacritty" "--command" "fish"; }
}
```

Use `spawn-sh` for variables, `~`, pipes, substitutions, and multiple commands:

```kdl
binds {
    Mod+P { spawn-sh "wl-mirror $(niri msg --json focused-output | jq --raw-output .name)"; }
}
```

Check `niri msg action ACTION --help` for CLI arguments. KDL properties and CLI flags use different syntax.

- `quit skip-confirmation=true` bypasses the confirmation dialog.
- `do-screen-transition --delay-ms 100` is useful before theme changes.
- Screenshot actions can set `write-to-disk=false` and `show-pointer=true/false`.
- `toggle-keyboard-shortcuts-inhibit` is an escape hatch for remote-desktop or KVM clients.
- `allow-when-locked=true` only belongs on spawn binds that must work under lock, such as a locker recovery bind.

Switch event bindings live in `switch-events {}` and currently support `spawn`. They always run, even when locked.

## Outputs and Workspaces

Use `niri msg outputs` or `niri msg --json outputs` to discover connector names, monitor make/model/serial, modes, and VRR support. Outputs can match connector names such as `eDP-1` or a manufacturer/model/serial string. Output names are case-insensitive.

Mode strings are `<width>x<height>` or `<width>x<height>@<refresh>`. Refresh rates must match exactly, including three decimals, as shown by Niri.

Output positions use logical pixels after scale and transform. A 3840x2160 output at scale 2 has logical size 1920x1080. Overlapping explicit positions cause Niri to place outputs automatically and warn.

Named workspaces are top-level `workspace "name"` entries. They persist when empty and can be targeted by actions and `open-on-workspace` rules. Dynamic workspace indexes are positions on the currently focused monitor, not stable workspace identities.

On unstable, repeat `open-on-output` in a named workspace or window rule to list preferred outputs in priority order. Named workspaces reevaluate the list on hotplug and move back when a preferred monitor returns. Window rules choose only at opening.

To insert a workspace next to an existing one, use the native action where available, e.g. `move-window-to-new-workspace-below "chat" focus=false` in a bind.

Output and named workspace `layout {}` overrides accept most top-level layout options. To unset a flag in an override, write it as `false`.

## Window and Layer Rules

Within a rule, any `match` suffices and any `exclude` vetoes it. Conditions on a single `match` must all hold. Rules are processed in order. Put broad defaults first and specific rules later:

```kdl
window-rule {
    open-maximized true
}

window-rule {
    match app-id="Alacritty"
    open-maximized false
}
```

Use raw KDL strings for regexes that contain many backslashes:

```kdl
window-rule {
    match app-id=r#"^org\.keepassxc\.KeePassXC$"#
}
```

Find window `title` and `app-id` with `niri msg pick-window`. Find layer-shell namespaces with `niri msg layers`.

Window opening properties apply only during initial configure: `default-column-width`, `default-window-height`, `open-on-output`, `open-on-workspace`, `open-maximized`, `open-maximized-to-edges`, `open-fullscreen`, `open-floating`, and `open-focused`.

Continuous window properties include `opacity`, `block-out-from`, `variable-refresh-rate`, `default-column-display`, `default-floating-position`, `scroll-factor`, `focus-ring`, `border`, `shadow`, `tab-indicator`, `geometry-corner-radius`, `clip-to-geometry`, `tiled-state`, `background-effect`, `popups`, and size overrides.

On unstable, `variable-refresh-rate "fullscreen-only"` restricts on-demand VRR to fullscreen. Use `offscreen-fps` only for apps that need to keep rendering while invisible, as it increases resource use.

Do not use matchers that only become meaningful after opening, such as `is-floating`, to control opening properties.

Layer rules mirror window rule matching but use `namespace`, `at-startup`, and `layer`. Layer rules can set opacity, screencast blocking, shadows, geometry radius, backdrop placement, background effects, and popup behavior.

## Startup and Environment

Use `spawn-at-startup` for argv-style startup commands and `spawn-sh-at-startup` for shell commands. For long-running desktop components, prefer systemd user services wanted by `niri.service` when Niri is started via `niri-session` or a display manager.

`environment {}` affects processes spawned by Niri, but not processes started by systemd. For variables needed by systemd-started apps, use the login shell/session environment path instead.

Niri sessions should include a notification daemon, portals, an authentication agent, and xwayland-satellite if X11 apps are needed. Avoid setting `GDK_BACKEND` globally because it can break screencast portals.
