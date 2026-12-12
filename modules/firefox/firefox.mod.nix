{ inputs, ... }:
{
  flake.nixosModules.firefox =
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

      # Keep the newer messenger and its Nim dependencies in sync.
      tridactylNative = pkgs.tridactyl-native.overrideNimAttrs {
        version = "0.5.0";
        src = pkgs.fetchFromGitHub {
          owner = "tridactyl";
          repo = "native_messenger";
          rev = "a5066041c50781e7aae077fac1dc3c600e33b692";
          hash = "sha256-lOBiWLQp28jIxrmYDYnNfxfFXmSgneKU4ZrHpoHZ9ik=";
        };
        lockFile = ./tridactyl-native-lock.json;
      };
    in
    {
      hjem.users.${user.name}.xdg.config.files = {
        "mozilla/firefox/hey/chrome/userChrome.css".source = ./userChrome.css;
        "mozilla/firefox/hey/user.js".source = ./user.js;
      };

      programs.firefox = {
        enable = true;
        package = inputs.firefox-nightly.packages.${system}.firefox-nightly-bin;
        nativeMessagingHosts.packages = singleton tridactylNative;

        policies = {
          DontCheckDefaultBrowser = true;
          DisablePocket = true;
          DisableAppUpdate = true;
        };
      };
    };
}
