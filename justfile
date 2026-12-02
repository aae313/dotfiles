set shell := ["fish", "-c"]

switch:
    #!/usr/bin/env fish

    set -l log (mktemp)
    trap "rm -f $log" EXIT

    nh os switch 2>&1 | tee "$log"
    set -l code $pipestatus[1]

    if test "$code" -ne 0
        bat --paging never --plain "$log"
        exit "$code"
    end

boot:
    nh os boot -- --impure

repair:
    nix-store --verify --check-contents --repair

alias curgen := history

up:
    nix --extra-experimental-features pipe-operators flake update
    nh os switch -- --extra-experimental-features pipe-operators --impure

history:
    nix profile history --profile /nix/var/nix/profiles/system

clean:
    sudo nix profile wipe-history --profile /nix/var/nix/profiles/system

gc:
    nix store gc

gitgc:
    git reflog expire --expire-unreachable=now --all
    git gc --prune=now

push:
    #!/usr/bin/env fish

    set -l message (date "+%Y-%m-%d %H:%M:%S")
    read --prompt-str "Details: " extra
    set extra (string trim -- "$extra")
    if test -n "$extra"
        set message "$message: $extra"
    end

    jj describe --message "$message"
    and jj bookmark move main --to @
    and jj git push --bookmark main
