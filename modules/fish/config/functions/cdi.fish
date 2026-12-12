function cdi --description "Search directories with fzf and cd into the selected one"
    set --local search_root $argv[1]

    if test -z "$search_root"
        set search_root .
    else if not test -d "$search_root"
        echo "cdi: not a directory: $search_root" >&2
        return 1
    end

    fd --type directory --hidden --follow --exclude .git --print0 -- . "$search_root" \
        | command fzf --no-multi --read0 --print0 \
        --prompt="Directories> " \
        --query=(commandline) \
        --preview='eza --all --color=always --icons=always --group-directories-first --tree --level=2 -- {}' \
        --preview-window="right:60%:wrap" \
        | read --local --null directory
    and cd -- "$directory"
end
