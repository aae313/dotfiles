_: {
  flake.nixosModules.zmx =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.lists) singleton;
      inherit (lib.meta) getExe;

      inherit (config.local) user;
    in
    {
      # Preserve Neovim's Ctrl+\ terminal-mode binding.
      environment.sessionVariables.ZMX_NO_DETACH_KEY = "1";

      hjem.users.${user.name} = {
        packages = singleton pkgs.zmx;

        rum.programs.fish.config = /* fish */ ''
          if status is-interactive
              function _zmx_env_hook --on-event fish_prompt
                  if test -n "$ZMX_SESSION"
                      for line in (${getExe pkgs.zmx} print-env .)
                          if string match --quiet -- "-*" "$line"
                              set --erase (string sub --start 2 -- "$line")
                          else
                              set --global --export (string split --max 1 -- "=" "$line")
                          end
                      end
                  end
              end
          end
        '';

        rum.programs.starship.settings.env_var.ZMX_SESSION = {
          symbol = " ";
          format = "[$symbol$env_value]($style) ";
          description = "zmx session name";
          style = "bold magenta";
        };
      };
    };
}
