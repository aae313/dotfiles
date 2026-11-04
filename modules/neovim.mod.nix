{ inputs, ... }:
{
  flake.nixosModules.neovim =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.lists) singleton;

      inherit (config.local) user;
      inherit (config.local.theme) fonts;
    in
    {
      programs.neovim = {
        enable = true;
        package = inputs.neovim-nightly.packages.${pkgs.stdenv.hostPlatform.system}.default;
        vimAlias = true;
        viAlias = true;
      };

      # environment.systemPackages =
      #   singleton
      #   <| pkgs.neovide.overrideAttrs (old: {
      #     src = old.src.overrideAttrs {
      #       outputHash = "sha256-trl/YctM/E9vIXeJfwBEZLfNK7LS5fEaWthTbeg7Ba0=";
      #     };
      #     cargoHash = "sha256-WS44afUizU6qhXQY77TayNRvlUoS6GrBZ/uaXk+gjU0=";
      #
      #     # Fontconfig can return a fallback for the test's nonexistent font family.
      #     checkFlags = (old.checkFlags or [ ]) ++ [
      #       "--skip=renderer::fonts::font_loader::tests::caches_failed_font_keys"
      #     ];
      #   });

      hjem.users.${user.name} = {
        rum.programs.neovide = {
          enable = true;
          package = null;
          settings = {
            fork = true;
            frame = "full";
            idle = true;
            "no-multigrid" = false;
            theme = "auto";
            "title-hidden" = true;
            vsync = true;
            wsl = false;

            font = {
              normal = [
                fonts.mono
                "Noto Color Emoji"
              ];
              size = 12;
            };
          };
        };

        xdg.data.files."applications/nv.desktop".text = /* ini */ ''
          [Desktop Entry]
          Type=Application
          Name=nv
          GenericName=Text Editor
          Exec=${user.home}/.local/bin/nv %F
          Terminal=false
          Categories=Utility;TextEditor;
          MimeType=text/plain;
        '';
      };
    };
}
