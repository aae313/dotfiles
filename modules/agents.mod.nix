{ inputs, ... }:
{
  flake.nixosModules.ai-tools =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.generators) toJSON;
      inherit (lib.lists) singleton;
      inherit (lib.meta) getExe;
      inherit (pkgs.stdenv.hostPlatform) system;

      inherit (config.local) user;
    in
    {
      environment.etc."codex/config.toml".text = /* toml */ ''
        [analytics]
        enabled = false
      '';

      hjem.users.${user.name} = {
        packages = [
          inputs.codex-cli-nix.packages.${system}.default
          inputs.claude-code-nix.packages.${system}.default
        ];

        files.".claude/rules/nixos.md".text = /* markdown */ ''
          - Prefer Nix 3 commands and Fish-compatible shell examples.
          - Prefer `jj` for version control.
          - Prefer `cargo clippy` for checks and `cargo nextest run` for tests when available.
          - Never search the entire `/nix/store`. Resolve specific store paths from the flake first.
        '';

        files.".claude/settings.json" = {
          type = "copy";
          text = toJSON { } {
            "$schema" = "https://json.schemastore.org/claude-code-settings.json";

            env = {
              CLAUDE_BASH_NO_LOGIN = "1";
              CLAUDE_CODE_EAGER_FLUSH = "1";
              CLAUDE_CODE_FORCE_GLOBAL_CACHE = "1";
              MCP_CONNECTION_NONBLOCKING = "1";
              USE_BUILTIN_RIPGREP = "0";
              CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING = "1";
              CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS = "1";
              CLAUDE_CODE_PLAN_V2_AGENT_COUNT = "5";
              CLAUDE_CODE_PLAN_V2_EXPLORE_AGENT_COUNT = "5";
              ENABLE_MCP_LARGE_OUTPUT_FILES = "1";
              ENABLE_TOOL_SEARCH = "auto:5";
              MAX_THINKING_TOKENS = "31999";
              CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = "1";
              DISABLE_AUTOUPDATER = "1";
              DISABLE_ERROR_REPORTING = "1";
              DISABLE_INSTALLATION_CHECKS = "1";
              DISABLE_TELEMETRY = "1";
              CLAUDE_CODE_DISABLE_TERMINAL_TITLE = "1";
              CLAUDE_CODE_HIDE_ACCOUNT_INFO = "1";
              DISABLE_COST_WARNINGS = "1";
            };

            attribution = {
              commit = "";
              pr = "";
            };

            permissions = {
              allow = [
                "Bash(rg *)"
                "Bash(fd *)"
                "Bash(cat *)"
                "Bash(ls *)"
                "Bash(pwd)"
                "Bash(head *)"
                "Bash(tail *)"
                "Bash(wc *)"
                "Bash(file *)"
                "Bash(stat *)"
                "Bash(jj bookmark list *)"
                "Bash(jj config get *)"
                "Bash(jj config list *)"
                "Bash(jj config path *)"
                "Bash(jj diff *)"
                "Bash(jj evolog *)"
                "Bash(jj file annotate *)"
                "Bash(jj file list *)"
                "Bash(jj file search *)"
                "Bash(jj file show *)"
                "Bash(jj git colocation status *)"
                "Bash(jj git remote list *)"
                "Bash(jj git root *)"
                "Bash(jj help *)"
                "Bash(jj interdiff *)"
                "Bash(jj log *)"
                "Bash(jj op diff *)"
                "Bash(jj op log *)"
                "Bash(jj op show *)"
                "Bash(jj operation diff *)"
                "Bash(jj operation log *)"
                "Bash(jj operation show *)"
                "Bash(jj resolve --list *)"
                "Bash(jj root *)"
                "Bash(jj show *)"
                "Bash(jj sparse list *)"
                "Bash(jj st *)"
                "Bash(jj status *)"
                "Bash(jj tag list *)"
                "Bash(jj util completion *)"
                "Bash(jj util config-schema *)"
                "Bash(jj util markdown-help *)"
                "Bash(jj version *)"
                "Bash(jj workspace list *)"
                "Bash(jj workspace root *)"
                "Bash(gh auth status *)"
                "Bash(gh cache list *)"
                "Bash(gh gist list *)"
                "Bash(gh gist view *)"
                "Bash(gh issue list *)"
                "Bash(gh issue status *)"
                "Bash(gh issue view *)"
                "Bash(gh label list *)"
                "Bash(gh pr checks *)"
                "Bash(gh pr diff *)"
                "Bash(gh pr list *)"
                "Bash(gh pr status *)"
                "Bash(gh pr view *)"
                "Bash(gh release list *)"
                "Bash(gh release view *)"
                "Bash(gh repo list *)"
                "Bash(gh repo view *)"
                "Bash(gh ruleset check *)"
                "Bash(gh ruleset list *)"
                "Bash(gh ruleset view *)"
                "Bash(gh run list *)"
                "Bash(gh run view *)"
                "Bash(gh search *)"
                "Bash(gh status *)"
                "Bash(gh variable get *)"
                "Bash(gh variable list *)"
                "Bash(gh workflow list *)"
                "Bash(gh workflow view *)"
                "WebFetch(domain:github.com)"
                "WebFetch(domain:docs.github.com)"
                "WebFetch(domain:anthropic.com)"
                "WebFetch(domain:docs.anthropic.com)"
                "WebFetch(domain:code.claude.com)"
                "Read(//etc/profiles/**)"
                "Read(//nix/store/**)"
                "Read(//run/current-system/**)"
                "Glob"
                "Grep"
                "LSP"
                "WebSearch"
                "TaskCreate"
                "TaskUpdate"
                "TaskGet"
                "TaskList"
                "TaskOutput"
                "TaskStop"
              ];
              ask = [
                "Bash(git commit *)"
                "Bash(git push *)"
                "Bash(jj file track *)"
                "Bash(rm *)"
              ];
              defaultMode = "auto";
              deny = [
                "Bash(find /nix/store *)"
                "Bash(find /nix/store/ *)"
              ];
            };

            statusLine = {
              type = "command";
              command = "claude-code-statusline";
            };

            enabledPlugins = {
              "clangd-lsp@claude-plugins-official" = true;
              "code-review@claude-plugins-official" = true;
              "code-simplifier@claude-plugins-official" = true;
              "rust-analyzer-lsp@claude-plugins-official" = true;
              "lua-lsp@claude-plugins-official" = true;
            };

            alwaysThinkingEnabled = true;

            effortLevel = "high";

            modelSettings = {
              "claude-opus-5-5" = {
                effortLevel = "high";
              };
            };

            tui = "fullscreen";

            skipDangerousModePermissionPrompt = true;

            theme = "dark";

            hooks.WorktreeCreate = singleton {
              hooks = singleton {
                type = "command";
                command = /* bash */ ''
                  set -eu
                  name=$(${getExe pkgs.jq} --exit-status --raw-output '.name | strings | select(test("^[a-zA-Z0-9_-]+$"))')
                  root=$(${getExe pkgs.jujutsu} workspace root)
                  workspace="$root-claude-$name"
                  ${getExe pkgs.jujutsu} workspace add "$workspace" >&2
                  printf '%s\n' "$workspace"
                '';
              };
            };

            hooks.WorktreeRemove = singleton {
              hooks = singleton {
                type = "command";
                command = /* bash */ ''
                  set -eu
                  workspace=$(${getExe pkgs.jq} --exit-status --raw-output '.worktree_path')
                  # jj defaults the workspace name to the destination basename.
                  ${getExe pkgs.jujutsu} workspace forget -- "''${workspace##*/}"
                '';
              };
            };
          };
        };
      };
    };
}
