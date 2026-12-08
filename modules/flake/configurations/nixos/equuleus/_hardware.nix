{ lib, ... }:
{
  fileSystems = {
    "/boot/firmware" = {
      device = "/dev/disk/by-label/FIRMWARE";
      fsType = "vfat";
      options = [
        "noatime"
        "noauto"
        "x-systemd.automount"
        "x-systemd.idle-timeout=1min"
      ];
    };
    "/" = {
      device = "/dev/disk/by-label/NIXOS_SD";
      fsType = "ext4";
      options = [ "noatime" ];
    };
  };

  swapDevices = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";

  hardware.raspberry-pi.config.all = {
    base-dt-params.spi.enable = true;

    # TODO https://github.com/nvmd/nixos-raspberrypi/issues/254
    dt-overlays.vc4-kms-v3d.params.cma-128.enable = true;
  };
}
