function ls --wraps eza --description 'List files with eza (common options)'
    command eza --header --git --icons --color=auto --group-directories-first --sort=extension $argv
end
