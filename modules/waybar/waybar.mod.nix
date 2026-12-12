{ config, ... }:
let
  inherit (config.flake.lib) linkConfigDir;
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
          "waybar/config.jsonc".text =
            replaceString "@nixosIcon@" "${./config/nixos.svg}" <| fileContents ./config/config.jsonc;
        };
      };
    };
}
