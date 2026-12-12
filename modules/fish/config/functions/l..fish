function l. --wraps eza --description 'List only dotfiles in the current directory'
    command eza --all --ignore-glob='[!.]*' $argv
end
