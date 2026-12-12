function clip
    if test (count $argv) -eq 0
        echo "clip: missing file" >&2
        return 1
    end

    set --local files (path filter --type file --null-out -- $argv | string split0)
    if not set --query files[1]
        echo "clip: no regular files" >&2
        return 1
    end

    for file in $files
        printf '== file: %s ==\n' (realpath --zero -- "$file" | string split0)
        command cat -- "$file"
    end | wl-copy
end
