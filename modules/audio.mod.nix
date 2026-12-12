_: {
  flake.nixosModules.audio =
    { config, lib, ... }:
    let
      inherit (lib.lists) singleton;
    in
    {
      environment.variables = {
        SDL_AUDIODRIVER = "pipewire";
        ALSOFT_DRIVERS = "pipewire";
      };

      environment.systemPackages = singleton config.services.pipewire.package.jack;

      services.pipewire = {
        enable = true;
        alsa = {
          enable = true;
          support32Bit = true;
        };
        audio.enable = true;
        wireplumber.enable = true;
        pulse.enable = true;
      };
    };
}
