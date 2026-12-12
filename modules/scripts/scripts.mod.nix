{ config, ... }:
let
  inherit (config.flake.lib) relativeTo;
in
{
  flake.nixosModules.scripts =
    { config, lib, ... }:
    let
      inherit (lib.attrsets) genAttrs' nameValuePair;
      inherit (lib.filesystem) listFilesRecursive;

      inherit (config.local) user;
      sourceDir = ./bin;
      checkoutBinDir = "${user.flakeDir}/modules/scripts/bin";
    in
    {
      # Link the checkout so edits take effect without activating a generation.
      hjem.users.${user.name}.files = genAttrs' (listFilesRecursive sourceDir) (
        path:
        let
          relativePath = relativeTo sourceDir path;
        in
        nameValuePair ".local/bin/${relativePath}" {
          type = "symlink";
          source = "${checkoutBinDir}/${relativePath}";
          executable = true;
        }
      );
    };
}
