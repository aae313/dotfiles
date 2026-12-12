function objdump --wraps llvm-objdump --description 'Prefer llvm-objdump when available'
    if command --query llvm-objdump
        command llvm-objdump $argv
    else
        command objdump $argv
    end
end
