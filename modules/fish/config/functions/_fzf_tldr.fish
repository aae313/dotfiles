function _fzf_tldr --description "Search tldr using fzf"
    fd --print0 --extension md . ~/.cache/tealdeer/tldr-pages/pages/{linux,common} \
        | sed -z 's/.*\///; s/\.md$//' \
        | command fzf --no-multi --read0 --print0 --query=(commandline) --preview 'fish -c "tldr {}"' --preview-window right:75% \
        | read --local --null cmd

    if test $status -eq 0
        tldr "$cmd"
    end
end
