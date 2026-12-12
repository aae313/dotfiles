function nm --wraps llvm-nm --description 'Prefer llvm-nm when available'
    if command --query llvm-nm
        command llvm-nm $argv
    else
        command nm $argv
    end
end
