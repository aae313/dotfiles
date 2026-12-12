_: {
  flake.nixosModules.kitty =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.attrsets) attrNames mapAttrsToList;
      inherit (lib.lists) map;
      inherit (lib.meta) getExe;

      inherit (config.local) user;
      inherit (config.local.theme) fonts palette;

      activeBackground = "#${palette.bgMain}";
      inactiveBackground = "#${palette.bgMainTinted}";

      kittyWatcher = pkgs.writeText "kitty-watcher.py" /* python */ ''
        import re
        from typing import Any

        from kitty.boss import Boss
        from kitty.window import Window

        ACTIVE_BG = "${activeBackground}"
        INACTIVE_BG = "${inactiveBackground}"

        def set_background(boss: Boss, window: Window, is_focused: bool) -> None:
            background = ACTIVE_BG if is_focused else INACTIVE_BG
            boss.call_remote_control(
                window,
                ("set-colors", f"--match=id:{window.id}", f"background={background}"),
            )

        def on_focus_change(boss: Boss, window: Window, data: dict[str, Any]) -> None:
            set_background(boss, window, data["focused"])

        def on_cmd_startstop(boss: Boss, window: Window, data: dict[str, Any]) -> None:
            if data["is_start"]:
                match = re.match(r"\s*(?:\S+/)?(claude|codex)(?:\s|$)", data["cmdline"])
                if match:
                    window.set_user_var("agent_cli", match[1])
            elif "agent_cli" in window.user_vars:
                window.set_user_var("agent_cli", None)
      '';

      kittySettings = {
        active_tab_font_style = "bold";
        allow_remote_control = "yes";
        bold_font = "auto";
        bold_italic_font = "auto";
        confirm_os_window_close = "1";
        cursor_beam_thickness = "2";
        cursor_blink_interval = "0";
        cursor_shape = "beam";
        cursor_trail = "1";
        cursor_trail_decay = "0.1 0.3";
        cursor_trail_start_threshold = "0";
        enabled_layouts = "tall:bias=50;full_size=1;mirrored=false,stack,splits";
        focus_follows_mouse = "yes";
        font_family = ''family="${fonts.mono}"'';
        font_size = "12";
        hide_window_decorations = "yes";
        inactive_tab_font_style = "normal";
        # inactive_text_alpha = "0.90";
        italic_font = "auto";
        linux_display_server = "wayland";
        listen_on = "unix:\${XDG_RUNTIME_DIR}/kitty-{kitty_pid}";
        mouse_hide_wait = "1";
        notify_on_cmd_finish = "unfocused 5";
        scrollback_fill_enlarged_window = "yes";
        scrollback_lines = "10000";
        scrollback_pager = "${getExe pkgs.ov} --wrap=false -";
        scrollback_pager_history_size = "64";
        shell = getExe pkgs.fish;
        shell_integration = "enabled";
        tab_bar_edge = "top";
        tab_bar_style = "slant";
        update_check_interval = "0";
        watcher = "${kittyWatcher}";
        wayland_enable_ime = "no";
      };

      globalMappings = {
        "alt+1" = "goto_tab 1";
        "alt+2" = "goto_tab 2";
        "alt+3" = "goto_tab 3";
        "alt+4" = "goto_tab 4";
        "alt+5" = "goto_tab 5";
        "alt+6" = "goto_tab 6";
        "alt+7" = "goto_tab 7";
        "alt+8" = "goto_tab 8";
        "alt+9" = "goto_tab -1";
        "alt+[" = "previous_window";
        "alt+]" = "next_window";
        "alt+w" = "next_window";
        "ctrl++" = "change_font_size all +1.0";
        "ctrl+-" = "change_font_size all -1.0";
        "ctrl+0" = "change_font_size all 0";
        "ctrl+;" = "command_palette";
        "ctrl+alt+[" = "move_tab_backward";
        "ctrl+alt+]" = "move_tab_forward";
        "ctrl+alt+b" = "detach_window new-tab";
        "ctrl+alt+j" = "layout_action decrease_num_full_size_windows";
        "ctrl+alt+k" = "layout_action increase_num_full_size_windows";
        "ctrl+alt+m" = "layout_action mirror toggle";
        "ctrl+alt+o" = "detach_window ask";
        "ctrl+alt+shift+o" = "detach_tab ask";
        "ctrl+alt+w" = "layout_action bias 50 62 70";
        "ctrl+enter" = "launch --type=tab --cwd=current";
        "ctrl+equal" = "change_font_size all +1.0";
        "ctrl+shift+c" = "copy_to_clipboard";
        "ctrl+shift+v" = "paste_from_clipboard";
      };

      # Neovim sets in_editor so these shortcuts can be passed through with no_op.
      nonEditorMappings = {
        "alt+enter" = "launch --location=vsplit --cwd=current";
        "alt+shift+q" = "close_window_with_confirmation ignore-shell";
        "alt+space" = "toggle_layout stack";
        "alt+tab" = "next_tab";
        "ctrl+/" = "search_scrollback";
        "ctrl+alt+e" = "kitten hints --type linenum";
        "ctrl+alt+f" = "kitten hints --type path --program -";
        "ctrl+alt+g" = "show_last_visited_command_output";
        "ctrl+alt+shift+f" = "kitten choose-files";
        "ctrl+alt+y" = "copy_last_command_output";
        "ctrl+s" = "show_scrollback";
        "ctrl+shift+-" = "show_last_command_output";
        "ctrl+shift+g" = "show_last_command_output";
        "ctrl+shift+p" = "command_palette";
        "ctrl+shift+x" = "scroll_to_prompt 1";
        "ctrl+shift+z" = "scroll_to_prompt -1";
      };

      kittyMaps = mapAttrsToList (key: action: "${key} ${action}") (globalMappings // nonEditorMappings);
      passThrough = condition: map (key: "--when-focus-on var:${condition} ${key} no_op");
      editorOverrides = passThrough "in_editor" <| attrNames nonEditorMappings;
      claudeOverrides = passThrough "agent_cli=claude" [
        "ctrl+enter"
        "ctrl+s"
        "ctrl+shift+-"
        "ctrl+shift+c"
      ];
      codexOverrides = passThrough "agent_cli=codex" [
        "ctrl+/"
        "ctrl+s"
      ];

      kittyColors = {
        background = activeBackground;
        foreground = "#${palette.fgMain}";
        selection_background = "#${palette.bgSelection}";
        selection_foreground = "#${palette.fgMain}";
        url_color = "#${palette.fgAlt}";
        cursor = "#${palette.fgMain}";
        cursor_text_color = "#${palette.bgMain}";

        active_tab_background = "#${palette.bgSelection}";
        active_tab_foreground = "#${palette.fgMain}";
        inactive_tab_background = "#${palette.bgTabOther}";
        inactive_tab_foreground = "#${palette.fgModeLineInactive}";

        active_border_color = "#${palette.blueWarmer}";
        inactive_border_color = "#${palette.border}";

        color0 = "#${palette.bgMain}";
        color1 = "#${palette.red}";
        color2 = "#${palette.green}";
        color3 = "#${palette.yellow}";
        color4 = "#${palette.blue}";
        color5 = "#${palette.magenta}";
        color6 = "#${palette.cyan}";
        color7 = "#${palette.termWhite}";

        color8 = "#${palette.termBrightBlack}";
        color9 = "#${palette.redWarmer}";
        color10 = "#${palette.greenCooler}";
        color11 = "#${palette.yellowWarmer}";
        color12 = "#${palette.blueWarmer}";
        color13 = "#${palette.magentaWarmer}";
        color14 = "#${palette.cyanCooler}";
        color15 = "#${palette.fgMain}";

        color16 = "#${palette.yellowWarmer}";
        color17 = "#${palette.redFaint}";
      };
    in
    {
      hjem.users.${user.name}.rum.programs.kitty = {
        enable = true;
        settings =
          kittySettings
          // kittyColors
          // {
            clear_all_shortcuts = "yes";
            map = kittyMaps ++ editorOverrides ++ claudeOverrides ++ codexOverrides;
          };
      };
    };

  flake.nixosModules.foot =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.meta) getExe;

      inherit (config.local) user;
      inherit (config.local.theme) fonts palette;
    in
    {
      programs.foot = {
        enable = true;
        xdg.serverAutostart = true;
      };

      hjem.users.${user.name}.rum.programs.foot = {
        enable = true;
        package = null;
        settings = {
          main = {
            "box-drawings-uses-font-glyphs" = "yes";
            "locked-title" = "no";
            shell = getExe pkgs.fish;
            font = "${fonts.mono}:size=12";
          };

          cursor = {
            style = "beam";
            "beam-thickness" = 2;
          };

          bell = {
            urgent = "yes";
            notify = "yes";
          };

          "key-bindings" = {
            "show-urls-launch" = "Control+Shift+u";
            "unicode-input" = "Control+Shift+i";
          };

          "colors-dark" = {
            cursor = "${palette.fgMain} ${palette.greenIntense}";
            foreground = palette.fgMain;
            background = palette.bgMain;
            "selection-foreground" = palette.fgMain;
            "selection-background" = palette.bgSelection;
            urls = palette.fgAlt;

            regular0 = palette.bgMain;
            regular1 = palette.red;
            regular2 = palette.green;
            regular3 = palette.yellow;
            regular4 = palette.blue;
            regular5 = palette.magenta;
            regular6 = palette.cyan;
            regular7 = palette.termWhite;

            bright0 = palette.termBrightBlack;
            bright1 = palette.redWarmer;
            bright2 = palette.greenCooler;
            bright3 = palette.yellowWarmer;
            bright4 = palette.blueWarmer;
            bright5 = palette.magentaWarmer;
            bright6 = palette.cyanCooler;
            bright7 = palette.fgMain;

            "16" = palette.yellowWarmer;
            "17" = palette.redFaint;
          };
        };
      };
    };
}
