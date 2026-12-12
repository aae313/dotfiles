function _fzf_tldr --description "Search tldr using fzf"
    tldr --list --color never \
        | command fzf --no-multi --query=(commandline) \
        --preview 'tldr --offline --color always -- {}' --preview-window right:75% \
        | read --local page
    and tldr -- "$page"
end
