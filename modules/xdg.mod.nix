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

      # Types missing from the applications' desktop entries.
      extraBrowserTypes = [
        "application/json"
        "application/x-extension-htm"
        "application/x-extension-html"
        "application/x-extension-shtml"
        "application/x-extension-xht"
        "application/x-extension-xhtml"
        "x-scheme-handler/about"
        "x-scheme-handler/ftp"
        "x-scheme-handler/unknown"
      ];

      sourceTypes = [
        "application/toml"
        "application/typescript"
        "application/x-fishscript"
        "application/xml"
        "application/yaml"
        "text/css"
        "text/javascript"
        "text/markdown"
        "text/rust"
        "text/x-c++hdr"
        "text/x-c++src"
        "text/x-chdr"
        "text/x-csrc"
        "text/x-go"
        "text/x-java"
        "text/x-log"
        "text/x-lua"
        "text/x-makefile"
        "text/x-nix"
        "text/x-python"
        "text/x-python3"
        "text/x-shellscript"
      ];

      imageTypes = [
        "image/avif"
        "image/bmp"
        "image/gif"
        "image/heif"
        "image/jpeg"
        "image/jxl"
        "image/png"
        "image/qoi"
        "image/svg+xml"
        "image/tiff"
        "image/webp"
        "image/x-farbfeld"
      ];

      mediaTypes = [
        "audio/aac"
        "audio/flac"
        "audio/mp4"
        "audio/mpeg"
        "audio/ogg"
        "audio/vnd.wave"
        "audio/webm"
        "audio/x-vorbis+ogg"
        "video/mp4"
        "video/mpeg"
        "video/ogg"
        "video/quicktime"
        "video/vnd.avi"
        "video/webm"
        "video/x-matroska"
      ];

      extraAssociations =
        genAttrs extraBrowserTypes (_: "firefox-nightly.desktop")
        // genAttrs sourceTypes (_: "nv.desktop")
        // genAttrs [ "audio/matroska" "audio/x-opus+ogg" "video/matroska" ] (_: "mpv.desktop");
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

        xdg.mime-apps = {
          added-associations = extraAssociations;

          default-applications =
            extraAssociations
            // genAttrs imageTypes (_: "imv.desktop")
            // genAttrs mediaTypes (_: "mpv.desktop")
            // {
              "application/xhtml+xml" = "firefox-nightly.desktop";
              "text/html" = "firefox-nightly.desktop";
              "x-scheme-handler/http" = "firefox-nightly.desktop";
              "x-scheme-handler/https" = "firefox-nightly.desktop";
              "text/plain" = "nv.desktop";
              "inode/directory" = "yazi.desktop";
            };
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
            dev.zellij.Zellij.desktop
          '';
        };

        rum.programs.mpv.enable = true;
      };
    };
}
