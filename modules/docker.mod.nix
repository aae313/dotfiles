_: {
  flake.nixosModules.docker =
    { config, lib, ... }:
    let
      inherit (lib.lists) singleton;
    in
    {
      virtualisation.docker.enable = true;

      users.users.${config.local.user.name}.extraGroups = singleton "docker";

      environment.persistence."/persist".directories = singleton "/var/lib/docker";
    };
}
