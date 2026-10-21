{
  config,
  ...
}:
{
  flake.nixosConfigurations.golden-wind = config.flake.lib.mkHost {
    hostName = "golden-wind";
    kernelPackages = pkgs: pkgs.linuxPackages_xanmod_latest;
  };
}
