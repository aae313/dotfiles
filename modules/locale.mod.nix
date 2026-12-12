_: {
  flake.nixosModules.locale =
    { config, lib, ... }:
    let
      inherit (lib.attrsets) genAttrs;
      inherit (lib.modules) mkDefault;
    in
    {
      i18n.defaultLocale = "en_US.UTF-8";
      i18n.extraLocaleSettings =
        genAttrs [
          "LANG"
          "LC_COLLATE"
          "LC_CTYPE"
          "LC_MESSAGES"
        ] (_: config.i18n.defaultLocale)
        // genAttrs [
          "LC_ADDRESS"
          "LC_IDENTIFICATION"
          "LC_MEASUREMENT"
          "LC_MONETARY"
          "LC_NAME"
          "LC_NUMERIC"
          "LC_PAPER"
          "LC_TELEPHONE"
          "LC_TIME"
        ] (_: "de_DE.UTF-8");

      time.timeZone = mkDefault "Europe/Berlin";

      console.keyMap = "us";
    };
}
