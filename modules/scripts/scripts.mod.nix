{ config, ... }:
let
  inherit (config.flake.lib) relativeTo;
in
{
  flake.nixosModules.scripts =
    { config, lib, ... }:
    let
      inherit (lib.attrsets) listToAttrs nameValuePair;
      inherit (lib.filesystem) listFilesRecursive;

      inherit (config.local) user;
      sourceDir = ./bin;
      checkoutBinDir = "${user.flakeDir}/modules/scripts/bin";
    in
    {
      hjem.users.${user.name}.files = listToAttrs (
        map (
          path:
          let
            relativePath = relativeTo sourceDir path;
          in
          nameValuePair ".local/bin/${relativePath}" {
            type = "symlink";
            source = "${checkoutBinDir}/${relativePath}";
            executable = true;
          }
        ) (listFilesRecursive sourceDir)
      );
    };
}
