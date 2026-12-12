function xrg
    if test (count $argv) -eq 0
        echo "xrg: missing search pattern" >&2
        return 1
    end

    set --local selections (command rg --files-with-matches --null -- $argv \
        | command fzf --read0 --print0 --exit-0 --preview 'bat --style=numbers --color=always -- {}' \
        | string split0)
    set --query selections[1]; and nv $selections
end
