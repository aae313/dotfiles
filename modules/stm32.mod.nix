_: {
  flake.nixosModules.stm32 =
    { config, pkgs, ... }:
    let
      inherit (config.local) user;
    in
    {
      hjem.users.${user.name}.packages = [
        pkgs.stm32cubemx
        pkgs.gcc-arm-embedded
        pkgs.cmake
        pkgs.gnumake
        pkgs.ninja
        pkgs.openocd
        pkgs.stlink
        pkgs.picocom
        pkgs.clang-tools
        pkgs.clang
        pkgs.git
        pkgs.usbutils
      ];

      services.udev.packages = [
        pkgs.openocd
        pkgs.stlink
      ];
    };
}
