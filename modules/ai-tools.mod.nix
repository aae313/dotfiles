{ inputs, ... }:
{
  flake.nixosModules.ai-tools =
    {
      config,
      pkgs,
      ...
    }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;

      inherit (config.local) user;
    in
    {
      hjem.users.${user.name}.packages = [
        inputs.codex-cli-nix.packages.${system}.default
        inputs.claude-code-nix.packages.${system}.default
      ];
    };
}
