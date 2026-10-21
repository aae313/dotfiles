{
  config,
  lib,
  ...
}:
let
  inherit (lib.lists) singleton;
in
{
  flake.nixosConfigurations.light = config.flake.lib.mkHost {
    hostName = "light";
    kernelPackages = pkgs: pkgs.linuxPackages_xanmod_latest;
    excludeModules = singleton "auto-cpufreq";
    extraModules = singleton { nix.settings.system-features = singleton "gccarch-znver4"; };
  };
}
