_: {
  flake.nixosModules.ripgrep =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.lists) singleton;

      inherit (config.local) user;
      inherit (config.hjem.users.${user.name}) xdg;
    in
    {
      environment.variables.RIPGREP_CONFIG_PATH = xdg.config.files."ripgrep/config".target;

      hjem.users.${user.name} = {
        packages = singleton pkgs.ripgrep;

        xdg.config.files."ripgrep/config".text = /* conf */ ''
          --smart-case
          --glob=!{/proc,*.lock}
        '';
      };
    };
}
