function jj_commit
    set --local message (date '+%Y-%m-%d %H:%M')
    read --local --prompt-str "Details: " extra; or return 1
    set extra (string trim -- "$extra")
    if test -n "$extra"
        set message "$message: $extra"
    end

    jj --no-pager commit --message "$message"
    and jj --no-pager bookmark move main --to @-
end
