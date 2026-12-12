function git_check
    set --local root (command git rev-parse --show-toplevel 2>/dev/null)
    or begin
        echo "git_check: not inside a Git repo" >&2
        return 1
    end

    echo "Repo: "(path basename -- "$root")
    echo "Path: $root"
    echo "Branch: "(command git branch --show-current)

    echo
    echo "Remotes:"
    command git remote --verbose

    echo
    echo "Status:"
    command git status --short
end
