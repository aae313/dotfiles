function xx --description 'Select files and open them with nv'
    argparse 'e=' -- $argv; or return

    set --local target $argv[1]
    set --query target[1]; or set target .

    if test -f "$target"
        nv "$target"
        return
    else if not test -d "$target"
        echo "xx: not a directory: $target" >&2
        return 1
    end

    set --local fd_args --type file --print0
    set --query _flag_e; and set --append fd_args --extension "$_flag_e"

    set --local selections (command fd $fd_args -- . "$target" \
        | command fzf --multi --read0 --print0 \
        | string split0)
    set --query selections[1]; and nv $selections
end
