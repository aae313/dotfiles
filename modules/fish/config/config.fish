if status is-interactive
    fish_config theme choose modus

    set --global fish_greeting
    set --global fish_key_bindings fish_vi_key_bindings
    fish_vi_key_bindings
    fish_user_key_bindings

    # Auto-name unnamed Zellij tabs from cwd while preserving manual renames.
    if set --query ZELLIJ
        function __zellij_rename_tab --on-variable PWD
            set --local name (path basename -- "$PWD")
            if test "$PWD" = "$HOME"
                set name "~"
            end

            set --local info (zellij action current-tab-info 2>/dev/null)
            or return
            set --local current (string replace --regex '^name: ' '' -- $info[1])

            if test "$current" = "$name"
                set --global __zellij_auto_tab_name "$name"
                return
            end

            if string match --quiet --regex '^Tab #[0-9]+$' -- "$current"
                or begin
                    set --query __zellij_auto_tab_name
                    and test "$current" = "$__zellij_auto_tab_name"
                end
                zellij action rename-tab -- "$name" >/dev/null 2>&1
                and set --global __zellij_auto_tab_name "$name"
            end
        end

        __zellij_rename_tab
    end
end
