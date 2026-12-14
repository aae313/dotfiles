{ config, ... }:
let
  inherit (config.flake.lib) linkConfigDir renderTheme;
in
{
  flake.nixosModules.zellij =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.lists) singleton;

      inherit (config.local) user;
      inherit (config.local.theme) fonts palette;

      autolockPlugin = pkgs.fetchurl {
        url = "https://github.com/fresh2dev/zellij-autolock/releases/download/0.3.0/zellij-autolock.wasm";
        hash = "sha256-IX4HG3hZge/aSAsnnRqY6G2iGXHPC8ft1F+LfGNZqwI=";
      };

      zjhintsPlugin = pkgs.fetchurl {
        url = "https://github.com/myah-mitchell/zjhints/releases/download/v0.5.2/zjhints.wasm";
        hash = "sha256-2WWaCMN8GDnk+fBqIzWRIOIqkQtDD/ofQDLP/sgSkAw=";
      };

      render = renderTheme (
        palette
        // {
          inherit (user) home;
          monoFont = fonts.mono;
        }
      );
    in
    {
      hjem.users.${user.name} = {
        packages = singleton pkgs.zellij;

        xdg.config.files = linkConfigDir ./config "zellij" // {
          "zellij/config.kdl".text = render ./config/config.kdl;
          "zellij/layouts/compact-tabs.kdl".text = render ./config/layouts/compact-tabs.kdl;
          "zellij/plugins/zellij-autolock.wasm".source = autolockPlugin;
          "zellij/plugins/zjhints.wasm".source = zjhintsPlugin;
        };
      };
    };
}
