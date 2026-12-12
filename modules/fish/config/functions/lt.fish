function lt --wraps eza --description 'List files with eza (tree view, level 2)'
    command eza --tree --level=2 --git --icons --color=auto --group-directories-first $argv
end
