{ inputs, ... }:
{
  flake.nixosModules.home =
    { lib, ... }:
    let
      inherit (lib.lists) singleton;
    in
    {
      imports = singleton inputs.hjem.nixosModules.hjem;

      hjem = {
        clobberByDefault = true;

        extraModules = singleton inputs.hjem-rum.hjemModules.default;
      };
    };
}
