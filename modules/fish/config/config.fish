if status is-interactive
    fish_config theme choose modus

    set --global fish_greeting
    set --global fish_key_bindings fish_vi_key_bindings
    fish_vi_key_bindings
    fish_user_key_bindings

    # Clear Kitty's editor flag even if Neovim crashed. Fish event handlers
    # must be loaded at startup.
    function __clear_in_editor --on-event fish_prompt
        printf '\033]1337;SetUserVar=in_editor\007'
    end
end
