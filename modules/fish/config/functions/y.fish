function y
    set --local cwd_file (mktemp --tmpdir yazi-cwd.XXXXXX); or return 1
    yazi $argv --cwd-file="$cwd_file"
    set --local result $status

    if read --local --null cwd <"$cwd_file"; and test -n "$cwd"; and test "$cwd" != "$PWD"
        builtin cd -- "$cwd"; or set result 1
    end

    rm --force -- "$cwd_file"
    return $result
end
