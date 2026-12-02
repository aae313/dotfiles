_: {
  flake.nixosModules.filesystems =
    { lib, ... }:
    let
      inherit (lib.lists) singleton;

      btrfsSubvolume = name: {
        device = "/dev/disk/by-label/NIXOS";
        fsType = "btrfs";
        options = [
          "noatime"
          "subvol=${name}"
          "compress=zstd:1"
        ];
      };
    in
    {
      fileSystems = {
        "/" = {
          device = "none";
          fsType = "tmpfs";
          options = [
            "size=12G"
            "mode=755"
          ];
        };

        "/persist" = btrfsSubvolume "persist" // {
          neededForBoot = true;
        };
        "/home" = btrfsSubvolume "home";
        "/nix" = btrfsSubvolume "nix" // {
          neededForBoot = true;
        };
        "/var/log" = btrfsSubvolume "log" // {
          neededForBoot = true;
        };

        "/boot" = {
          device = "/dev/disk/by-label/BOOT";
          fsType = "vfat";
          options = [
            "noatime"
            "fmask=0177"
            "dmask=0077"
          ];
        };
      };
      swapDevices = [ ];

      programs.compsize.enable = true;
      programs.btrfs-heatmap.enable = true;

      services = {
        fstrim.enable = true;

        btrfs.autoScrub = {
          enable = true;
          interval = "weekly";
          fileSystems = singleton "/nix";
        };
      };

      zramSwap = {
        enable = true;
        algorithm = "zstd";
        memoryPercent = 25;
      };
    };
}
