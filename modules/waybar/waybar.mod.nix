{ config, ... }:
let
  inherit (config.flake.lib) linkConfigDir renderTheme;
in
{
  flake.nixosModules.waybar =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.strings) fileContents replaceString;

      inherit (config.local) user;
      inherit (config.local.theme) palette radius;

      render = renderTheme (palette // { radius = toString radius; });
    in
    {
      programs.waybar.enable = true;

      systemd.user.services.waybar.path = [
        config.programs.niri.package
        pkgs.bash
        pkgs.jq
      ];

      hjem.users.${user.name} = {
        files.".local/bin/niri-taskbar".source = ./bin/niri-taskbar;

        xdg.config.files = linkConfigDir ./config "waybar" // {
          "waybar/style.css".text = render ./config/style.css;
          "waybar/niri-taskbar.jq".text = render ./config/niri-taskbar.jq;
          "waybar/config.jsonc".text =
            replaceString "@nixosIcon@" "${./config/nixos.svg}" <| fileContents ./config/config.jsonc;
        };
      };
    };
}
