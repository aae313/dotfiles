_: {
  flake.nixosModules.shell =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.attrsets) genAttrs;
      inherit (lib.lists) singleton;
      inherit (lib.meta) getExe;

      inherit (config.local) user;
      inherit (config.hjem.users.${user.name}) xdg;
    in
    {
      environment = {
        localBinInPath = true;

        shells = singleton pkgs.fish;

        shellAliases = genAttrs [ "ls" "ll" "l" ] (_: null);

        sessionVariables = {
          SHELL = getExe pkgs.fish;
          XDG_CONFIG_HOME = xdg.config.directory;
          XDG_CACHE_HOME = xdg.cache.directory;
          XDG_DATA_HOME = xdg.data.directory;
          XDG_STATE_HOME = xdg.state.directory;

          EDITOR = "nvim";
          VISUAL = "nvim";
          SUDO_EDITOR = "nvim";
        };

        variables = {
          CARGO_HOME = "${xdg.data.directory}/cargo";
          RUSTUP_HOME = "${xdg.data.directory}/rustup";
          NPM_CONFIG_INIT_MODULE = "${xdg.config.directory}/npm/config/npm-init.js";
          NPM_CONFIG_CACHE = "${xdg.cache.directory}/npm";
          NPM_CONFIG_TMP = "$XDG_RUNTIME_DIR/npm";
        };
      };

      programs.nano.enable = false;
    };
}
