{
  config,
  lib,
  ...
}:
let
  inherit (lib.lists) singleton;
in
{
  flake.nixosConfigurations.golden-wind = config.flake.lib.mkHost {
    hostName = "golden-wind";
    kernelPackages = pkgs: pkgs.linuxPackages_xanmod_latest;
    extraModules = singleton (
      { config, ... }:
      {
        services.openssh = {
          enable = true;
          settings = {
            PasswordAuthentication = false;
            KbdInteractiveAuthentication = false;
            PermitRootLogin = "no";
          };
        };

        users.users.${config.local.user.name}.openssh.authorizedKeys.keys =
          singleton "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMqPLz1VVjaPGsWaeAUnajDs/1awhmQLluvf+J+O9BOa light";
      }
    );
  };
}
