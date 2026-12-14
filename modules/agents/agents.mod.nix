{ config, inputs, ... }:
let
  inherit (config.flake.lib) relativeTo;
in
{
  flake.nixosModules.ai-tools =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.attrsets) genAttrs mapAttrs' nameValuePair;
      inherit (lib.filesystem) listFilesRecursive;
      inherit (lib.generators) toJSON;
      inherit (lib.lists) filter map singleton;
      inherit (lib.meta) getExe;
      inherit (lib.strings) escapeShellArg hasInfix hasSuffix removeSuffix;
      inherit (pkgs.stdenv.hostPlatform) system;

      inherit (config.local) user;
      inherit (config.hjem.users.${user.name}) xdg;

      localSkillNames =
        listFilesRecursive ./skills
        |> map (relativeTo ./skills)
        |> filter (hasSuffix "/SKILL.md")
        |> map (removeSuffix "/SKILL.md")
        |> filter (name: !hasInfix "/" name);

      skillSources =
        genAttrs localSkillNames (name: "${user.flakeDir}/modules/agents/skills/${name}")
        // genAttrs [
          "ast-grep"
          "ast-grep-outline"
        ] (name: "${inputs.ast-grep-skills}/ast-grep/skills/${name}");

      skillLinks = dir: mapAttrs' (
        name: source: nameValuePair "${dir}/${name}" {
          inherit source;
          clobber = false;
        }
      ) skillSources;

      antigravityDir = "${xdg.config.directory}/antigravity";
      agy = pkgs.writeShellScriptBin "agy" /* bash */ ''
        export ANTIGRAVITY_GEMINI_DIR=${escapeShellArg antigravityDir}
        export ANTIGRAVITY_APP_DATA_DIR="$ANTIGRAVITY_GEMINI_DIR/antigravity-cli"
        case "''${1-}" in
          agentapi|multicall|plugin-cli) ;;
          *) set -- "--gemini_dir=$ANTIGRAVITY_GEMINI_DIR" "$@" ;;
        esac
        exec ${getExe pkgs.antigravity-cli} "$@"
      '';

      instructions = /* markdown */ ''
        - Prefer Nix 3 commands and Fish-compatible shell examples.
        - Prefer `jj` for version control.
        - Prefer `cargo clippy` for checks and `cargo nextest run` for tests when available.
        - Never search the entire `/nix/store`. Resolve specific store paths from the flake first.
      '';

      allowedCommands = [
        "rg"
        "fd"
        "cat"
        "ls"
        "pwd"
        "head"
        "tail"
        "wc"
        "file"
        "stat"
        "jj bookmark list"
        "jj config get"
        "jj config list"
        "jj config path"
        "jj diff"
        "jj evolog"
        "jj file annotate"
        "jj file list"
        "jj file search"
        "jj file show"
        "jj git colocation status"
        "jj git remote list"
        "jj git root"
        "jj help"
        "jj interdiff"
        "jj log"
        "jj op diff"
        "jj op log"
        "jj op show"
        "jj operation diff"
        "jj operation log"
        "jj operation show"
        "jj resolve --list"
        "jj root"
        "jj show"
        "jj sparse list"
        "jj st"
        "jj status"
        "jj tag list"
        "jj util completion"
        "jj util config-schema"
        "jj util markdown-help"
        "jj version"
        "jj workspace list"
        "jj workspace root"
        "gh auth status"
        "gh cache list"
        "gh gist list"
        "gh gist view"
        "gh issue list"
        "gh issue status"
        "gh issue view"
        "gh label list"
        "gh pr checks"
        "gh pr diff"
        "gh pr list"
        "gh pr status"
        "gh pr view"
        "gh release list"
        "gh release view"
        "gh repo list"
        "gh repo view"
        "gh ruleset check"
        "gh ruleset list"
        "gh ruleset view"
        "gh run list"
        "gh run view"
        "gh search"
        "gh status"
        "gh variable get"
        "gh variable list"
        "gh workflow list"
        "gh workflow view"
      ];
      askCommands = [
        "git commit"
        "git push"
        "jj file track"
        "rm"
      ];
      deniedCommands = [
        "find /nix/store"
        "find /nix/store/"
      ];
      readPaths = [
        "/etc/profiles"
        "/nix/store"
        "/run/current-system"
      ];

      claudeCommand = command: if command == "pwd" then "Bash(pwd)" else "Bash(${command} *)";
      agyCommand = command: "command(${command})";
    in
    {
      environment.etc."codex/config.toml".text = /* toml */ ''
        [analytics]
        enabled = false
      '';

      hjem.users.${user.name} = {
        environment.sessionVariables.AGY_CLI_DISABLE_AUTO_UPDATE = "true";

        packages = [
          agy
          inputs.codex-cli-nix.packages.${system}.default
          inputs.claude-code-nix.packages.${system}.default
        ];

        xdg.config.files = skillLinks "antigravity/config/skills" // {
          "antigravity/config/rules/nixos.md".text = /* markdown */ ''
            ---
            trigger: always_on
            ---
            ${instructions}
          '';

          "antigravity/antigravity-cli/settings.json" = {
            type = "copy";
            text = toJSON { } {
              "$schema" = "https://antigravity.google/schemas/v1/settings.json";

              agentMode = "auto";
              toolPermission = "always-proceed";
              allowNonWorkspaceAccess = false;

              altScreenMode = "always";
              pickerGrouping = "grouped";
              useTerminalCursor = true;
              verbosity = "high";

              showFeedbackSurvey = false;
              showTips = false;
              useG1Credits = false;

              permissions = {
                allow = map agyCommand allowedCommands ++ singleton "read_file(*)";
                ask = map agyCommand [
                  "jj file track"
                  "rm"
                  "sudo"
                  "jj abandon"
                  "jj restore"
                  "jj git push"
                  "gh pr create"
                  "nix build"
                  "just switch"
                  "just boot"
                  "cargo clippy"
                  "cargo nextest"
                ];
                deny = map agyCommand deniedCommands ++ [
                  "command(git)"
                  "read_file(${config.users.users.${user.name}.home}/.ssh)"
                  "read_file(${config.users.users.${user.name}.home}/.gnupg)"
                ];
              };
            };
          };
        };

        files = skillLinks ".codex/skills" // skillLinks ".claude/skills" // {
          ".claude/rules/nixos.md".text = instructions;

          ".claude/settings.json" = {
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
                allow =
                  map claudeCommand allowedCommands
                  ++ [
                    "WebFetch(domain:github.com)"
                    "WebFetch(domain:docs.github.com)"
                    "WebFetch(domain:anthropic.com)"
                    "WebFetch(domain:docs.anthropic.com)"
                    "WebFetch(domain:code.claude.com)"
                  ]
                  ++ map (path: "Read(/${path}/**)") readPaths
                  ++ [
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
                ask = map claudeCommand askCommands;
                defaultMode = "auto";
                deny = map claudeCommand deniedCommands;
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
    };
}
