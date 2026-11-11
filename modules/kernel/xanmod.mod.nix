{ lib, ... }:
let
  inherit (lib.lists) filter singleton;
in
{
  flake.nixosModules.xanmod = {
    nixpkgs.overlays = singleton (
      _final: prev: {
        linuxPackages_xanmod_latest = prev.linuxPackages_xanmod_latest.extend (
          _final: prev: {
            kernel = prev.kernel.override (old: {
              # XanMod 7.3.3 already includes these type definitions.
              kernelPatches = filter (
                patch: patch.name != "tools-add-128-bit-integer-types-for-aarch64"
              ) old.kernelPatches;
            });
          }
        );
      }
    );
  };
}
