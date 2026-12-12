_: {
  flake.nixosModules.gtk =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.gvariant) mkInt32;
      inherit (lib.lists) singleton;

      inherit (config.local) user;
      inherit (config.local.theme) fonts;
      inherit (config.hjem.users.${user.name}.rum.misc) gtk;

      colloid = pkgs.colloid-gtk-theme.override {
        themeVariants = singleton "purple";
        tweaks = singleton "nord";
      };
    in
    {
      environment.variables = {
        XCURSOR_THEME = gtk.settings.cursor-theme-name;
        XCURSOR_SIZE = toString gtk.settings.cursor-theme-size;
      };

      hjem.users.${user.name}.rum.misc.gtk = {
        enable = true;
        bookmarks = [
          "file://${user.home}/misc/books Books"
          "file://${user.home}/Downloads Downloads"
          "file://${user.home}/dev Development"
        ];

        gtk2Location = ".config/gtk-2.0/gtkrc";
        packages = [
          pkgs.bibata-cursors
          colloid
          pkgs.tela-icon-theme
        ];
        settings = {
          application-prefer-dark-theme = true;
          cursor-theme-name = "Bibata-Modern-Classic";
          cursor-theme-size = 24;
          font-name = "${fonts.sans} 11";
          icon-theme-name = "Tela-dracula-dark";
          theme-name = "Colloid-Purple-Dark-Nord";
        };
      };

      programs.dconf = {
        enable = true;
        profiles.user.databases = singleton {
          settings."org/gnome/desktop/interface" = {
            inherit (gtk.settings) font-name;
            color-scheme = "prefer-dark";
            document-font-name = gtk.settings.font-name;
            monospace-font-name = "${fonts.mono} 12";
            cursor-theme = gtk.settings.cursor-theme-name;
            cursor-size = mkInt32 gtk.settings.cursor-theme-size;
            gtk-theme = gtk.settings.theme-name;
            icon-theme = gtk.settings.icon-theme-name;
          };
        };
      };
    };
}
