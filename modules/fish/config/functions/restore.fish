function restore --argument-names filename
    if test -z "$filename"
        echo "restore: missing file" >&2
        return 1
    end
    if test "$(path extension -- "$filename")" != .bak
        echo "restore: not a .bak file: $filename" >&2
        return 1
    end
    set --local original (path change-extension --null-out -- '' "$filename" | string split0)
    mv --no-clobber --no-target-directory -- "$filename" "$original"
end
