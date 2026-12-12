{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (lib.asserts) assertMsg;
  inherit (lib.attrsets)
    attrNames
    attrValues
    genAttrs'
    nameValuePair
    removeAttrs
    ;
  inherit (lib.filesystem) listFilesRecursive;
  inherit (lib.lists) singleton subtractLists;
  inherit (lib.path) removePrefix;
  inherit (lib.strings) concatStringsSep;

  # Keys are computed with `lib.path.removePrefix` (string stripping would leak
  # store paths under impure eval).
  relativeTo = root: path: lib.strings.removePrefix "./" <| removePrefix root path;
in
{
  flake.lib = {
    mkHost =
      {
        hostName,
        kernelPackages,
        excludeModules ? [ ],
        extraModules ? [ ],
      }:
      let
        inherit (config.flake) nixosModules;
        unknownModules = subtractLists (attrNames nixosModules) excludeModules;
        hostModule = { pkgs, ... }: {
          networking.hostName = hostName;
          boot.kernelPackages = kernelPackages pkgs;
        };
      in
      assert assertMsg (unknownModules == [ ])
        "mkHost ${hostName}: excludeModules names unknown modules: ${concatStringsSep " " unknownModules}";
      inputs.nixpkgs.lib.nixosSystem {
        modules =
          attrValues (removeAttrs nixosModules excludeModules) ++ singleton hostModule ++ extraModules;
      };

    inherit relativeTo;

    # Preserve the source directory structure under the XDG config destination.
    linkConfigDir =
      src: dest:
      genAttrs' (listFilesRecursive src) (
        path: nameValuePair "${dest}/${relativeTo src path}" { source = path; }
      );
  };
}
