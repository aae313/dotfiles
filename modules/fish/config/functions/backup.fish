function backup --argument-names filename
    if test -z "$filename"
        echo "backup: missing file" >&2
        return 1
    end
    mv --no-clobber --no-target-directory -- "$filename" "$filename.bak"
end
