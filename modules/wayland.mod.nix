_: {
  flake.nixosModules.wayland-session =
    { config, ... }:
    let
      inherit (config.local) user;
    in
    {
      environment.sessionVariables = {
        DISABLE_QT_COMPAT = "0";
        GDK_SCALE = "1";
        QT_QPA_PLATFORM = "wayland";
        QT_AUTO_SCREEN_SCALE_FACTOR = "1";
        QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
        SDL_VIDEODRIVER = "wayland";
        XDG_SESSION_TYPE = "wayland";
        NIXOS_OZONE_WL = "1";
        _JAVA_AWT_WM_NONREPARENTING = "1";
        GTK2_RC_FILES = config.hjem.users.${user.name}.environment.sessionVariables.GTK2_RC_FILES;
      };
    };

  flake.nixosModules.wayland-tools =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.lists) singleton;
      inherit (config.local) user;
    in
    {
      hjem.users.${user.name}.packages = [
        pkgs.dex
        pkgs.libnotify
        pkgs.wl-clipboard
        pkgs.grim
        pkgs.slurp
        pkgs.satty
        (pkgs.kooha.overrideAttrs (prev: {
          # The MP4 profile needs h264parse.
          buildInputs = prev.buildInputs ++ singleton pkgs.gst_all_1.gst-plugins-bad;
        }))
      ];

      programs.dconf.profiles.user.databases = singleton {
        settings."io/github/seadve/Kooha" = {
          capture-mode = "selection";
          profile-id = "mp4";
        };
      };
    };
}
