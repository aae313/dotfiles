function readelf --wraps llvm-readelf --description 'Prefer llvm-readelf when available'
    if command --query llvm-readelf
        command llvm-readelf $argv
    else
        command readelf $argv
    end
end
