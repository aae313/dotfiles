{ inputs, ... }:
{
  flake.nixosModules.ai-tools =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.lists) singleton;
      inherit (pkgs.stdenv.hostPlatform) system;

      inherit (config.local) user;
    in
    {
      nixpkgs.overlays = singleton (
        _final: prev: {
          opencode = prev.opencode.overrideAttrs (old: {
            node_modules = old.node_modules.overrideAttrs {
              outputHash = "sha256-prx9dX7kUvs/E3zopkaPk5LXh3xJAy5sZeum/W8L7cA=";
            };
          });
        }
      );

      hjem.users.${user.name}.packages = [
        pkgs.opencode
        inputs.codex-cli-nix.packages.${system}.default
      ];
    };
}
