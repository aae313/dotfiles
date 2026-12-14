# Visual Rules, Screencasting, and Advanced Options

## Window Effects

Background effects are configured through `background-effect {}` in `window-rule` and `layer-rule`, with global blur settings under top-level `blur {}`.

`blur true` enables blur behind a matched window or layer. `xray true` makes the effect see through to the wallpaper and is efficient because Niri can blur once and reuse the result. Non-xray blur (`xray false`) blurs whatever is below the window but is experimental and more expensive.

Windows must be semitransparent for background effects to be visible. Prefer configuring app/theme opacity where possible, then use Niri opacity rules only if needed.

For popups, use `popups {}` under the relevant window or layer rule. This affects Wayland `xdg-popup` popups, not client-emulated menus or input-method popups.

## Borders, Corners, and Client Decorations

Use top-level `prefer-no-csd` to ask clients to omit client-side decorations and make many windows rectangular. Restart apps after changing it.

Rounded corners for all windows:

```kdl
window-rule {
    geometry-corner-radius 12
    clip-to-geometry true
}
```

`geometry-corner-radius` affects border/focus-ring/shadow geometry. `clip-to-geometry true` clips the window contents and client-side shadows. Firefox and Thunderbird may draw their own one-pixel border; clipping can hide it.

If borders or focus rings show through transparent windows, use `prefer-no-csd` or `draw-border-with-background false`.

## Floating, Tabs, Maximize, and Fullscreen

Floating windows always appear above tiled windows and do not scroll. New dialogs and fixed-size windows often float automatically. Use `open-floating true/false` to force or prevent this during opening.

Tabbed columns are toggled with `toggle-column-tabbed-display`; focus and consume/expel actions still work. `tab-indicator` can be configured in `layout` or overridden per window rule.

Niri has three large-window concepts:

- Maximized column: `maximize-column`, equivalent to full column width while preserving gaps, struts, and borders.
- Maximized to edges: `maximize-window-to-edges`, an app-visible maximize state that ignores gaps/struts/borders but respects bars.
- Fullscreen: app-visible fullscreen that covers the entire output.

`toggle-windowed-fullscreen` tells an app it is fullscreen while leaving it as a normal managed window. This is useful for browser presentation screencasts.

## Screencasting Rules

Niri supports portal/PipeWire screencasts when running as a session with D-Bus, PipeWire, `xdg-desktop-portal-gnome`, and needed portal config. It also supports `wlr-screencopy`.

Use `block-out-from "screencast"` to hide windows or layers from portal screencasts. Use `block-out-from "screen-capture"` to hide from all captures, including many third-party screenshot tools.

On unstable, `block-out-from "screencast" kind="hide"` removes a window or layer from the capture. This can expose sensitive content underneath it. Keep the default black rectangle when the covered area must stay private.

Be careful with dynamic title matching for sensitive content. A title change is not synchronized with visible content, so a sensitive tab can be shown briefly before the title matcher updates.

Use `is-window-cast-target=true` to indicate windows targeted by ongoing window screencasts. It does not match windows merely visible in monitor screencasts.

Dynamic screencast target actions:

```kdl
binds {
    Mod+Ctrl+Shift+1 { set-dynamic-cast-window; }
    Mod+Ctrl+Shift+2 { set-dynamic-cast-monitor; }
    Mod+Ctrl+Shift+0 { clear-dynamic-cast-target; }
}
```

## Debug Options

The `debug {}` section is not covered by the normal config breaking-change policy. Use it only for diagnosing specific issues.

Useful debug entries:

- `preview-render "screencast"` or `"screen-capture"` to preview `block-out-from` behavior.
- `render-drm-device "/dev/dri/renderD129"` for hybrid GPU or kmsro black-screen issues.
- `disable-cursor-plane` for cursor-plane driver bugs.
- `force-disable-connectors-on-resume` for corrupted rendering or monitors not lighting after resume.
- `deactivate-unfocused-windows` for some Chromium/Electron notification or IME bugs.
- `skip-cursor-only-updates-during-vrr` for VRR cursor redraw issues, with known freezing caveats.

## Custom Animation Shaders

Custom shaders can be configured for `window-open`, `window-close`, and `window-resize`. Their interface has no backwards compatibility guarantee, so avoid them unless the user explicitly wants custom animation visuals.

Shader functions must be named:

- `vec4 open_color(vec3 coords_geo, vec3 size_geo)`
- `vec4 close_color(vec3 coords_geo, vec3 size_geo)`
- `vec4 resize_color(vec3 coords_curr_geo, vec3 size_curr_geo)`

Niri provides uniforms with a `niri_` prefix. Do not define your own `niri_` symbols. Shaders must handle coordinates outside `[0, 1]` because the shader area may be larger than the window geometry or the window may be off-screen.

When shader compilation fails, Niri logs a warning and falls back to the default or previous successfully compiled shader. In systemd sessions, check logs with `journalctl --user --unit=niri.service --follow`.
