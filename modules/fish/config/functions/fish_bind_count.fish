function fish_bind_count
    argparse h/help z/zero r/read -- $argv
    or return 1
    if test -n "$_flag_help"
        echo "Helper function to track count modifier with modal key bindings"
        echo "Usage: fish_bind_count [--help] [--zero] [--read] [DIGITS ...]"
        return
    end
    if set --query _flag_zero; or not set --query fish_bind_count
        set --global fish_bind_count 0
    end
    for arg in $argv
        string match --quiet --regex '^[0-9]+$' -- "$arg"; or return 1
        set --global fish_bind_count (string replace --regex '^0+(?=[0-9])' '' -- "$fish_bind_count$arg")
    end
    if set --query _flag_read
        set --local count "$fish_bind_count"
        set --global fish_bind_count 0
        if test "$count" = 0
            echo 1
            return 1
        else
            echo "$count"
        end
    end
end
