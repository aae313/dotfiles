_: {
  flake.nixosModules.user =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.options) mkOption;
      inherit (lib.types) str;

      inherit (config.local) user;
    in
    {
      options.local.user = {
        name = mkOption {
          type = str;
          default = "wasd";
        };

        home = mkOption {
          type = str;
          default = "/home/${user.name}";
        };

        flakeDir = mkOption {
          type = str;
          default = "${user.home}/nixos";
        };

        email = mkOption {
          type = str;
          default = "230780735+aae313@users.noreply.github.com";
        };

        handle = mkOption {
          type = str;
          default = "aae313";
        };
      };

      config.users = {
        mutableUsers = false;
        users.${user.name} = {
          inherit (user) home;
          isNormalUser = true;
          hashedPasswordFile = "/persist/passwd";
          shell = pkgs.fish;
          extraGroups = [
            "ydotool"
            "input"
            "i2c-dev"
            "libvirtd"
            "networkmanager"
            "video"
            "wheel"
            "systemd-journal"
            "plugdev"
            "dialout"
          ];
        };

        groups.plugdev = { };
      };
    };
}
