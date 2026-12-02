{ inputs, ... }:
{
  flake.nixosModules.impermanence =
    { lib, ... }:
    let
      inherit (lib.lists) singleton;
    in
    {
      imports = singleton inputs.impermanence.nixosModule;

      environment.persistence."/persist" = {
        hideMounts = true;
        directories = [
          "/etc/nix"
          "/etc/ssh"
          "/etc/NetworkManager/system-connections"
          "/var/cache/ccache"
          "/var/lib/nixos"
          "/var/lib/systemd/coredump"
        ];

        files = singleton "/etc/machine-id";
      };
    };
}
