function fbat
    if test (count $argv) -eq 0
        echo "fbat: missing file search pattern" >&2
        return 1
    end

    set --local files (command fd --type file --print0 -- $argv | string split0)

    if not set --query files[1]
        echo "fbat: no matching files" >&2
        return 1
    end

    if not set --query files[2]
        command bat -- $files[1]
        return $status
    end

    set --local selections (string join0 -- $files \
        | command fzf --read0 --print0 --exit-0 --preview 'bat --style=numbers --color=always -- {}' \
        | string split0)
    set --query selections[1]; and command bat -- $selections
end
