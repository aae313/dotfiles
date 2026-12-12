_: {
  flake.nixosModules.xdg =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.attrsets) genAttrs;
      inherit (lib.lists) singleton;

      inherit (config.local) user;

      browserTypes = [
        "application/json"
        "application/xhtml+xml"
        "application/x-extension-htm"
        "application/x-extension-html"
        "application/x-extension-shtml"
        "application/x-extension-xht"
        "application/x-extension-xhtml"
        "text/html"
        "x-scheme-handler/about"
        "x-scheme-handler/ftp"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "x-scheme-handler/unknown"
      ];
    in
    {
      environment.systemPackages = [
        pkgs.shared-mime-info
        pkgs.xdg-user-dirs
      ];

      xdg.portal = {
        enable = true;
        extraPortals = singleton pkgs.xdg-desktop-portal-gtk;
        xdgOpenUsePortal = true;
      };

      hjem.users.${user.name} = {
        files = {
          "misc".type = "directory";
          "misc/books".type = "directory";
          "Downloads".type = "directory";
          "dev".type = "directory";
        };

        xdg.mime-apps.default-applications =
          genAttrs browserTypes (_: singleton "firefox-nightly.desktop")
          // {
            "audio/*" = singleton "mpv.desktop";
            "video/*" = singleton "mpv.desktop";
            "image/*" = singleton "imv.desktop";
            "text/*" = singleton "nv.desktop";
            "inode/directory" = singleton "yazi.desktop";
          };

        xdg.config.files = {
          "user-dirs.conf".text = /* conf */ ''
            enabled=False
          '';

          "user-dirs.dirs".text = /* conf */ ''
            XDG_DESKTOP_DIR="${user.home}/misc"
            XDG_DOCUMENTS_DIR="${user.home}/misc"
            XDG_DOWNLOAD_DIR="${user.home}/Downloads"
            XDG_MUSIC_DIR="${user.home}/misc"
            XDG_PICTURES_DIR="${user.home}/misc"
            XDG_PUBLICSHARE_DIR="${user.home}/misc"
            XDG_TEMPLATES_DIR="${user.home}/misc"
            XDG_VIDEOS_DIR="${user.home}/misc"
            XDG_BOOKS_DIR="${user.home}/misc/books"
            XDG_DEV_DIR="${user.home}/dev"
          '';

          "xdg-terminals.list".text = /* conf */ ''
            kitty.desktop
          '';
        };

        rum.programs.mpv.enable = true;
      };
    };
}
