{ modulesPath, pkgs, ... }:
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # every entry keeps a whole old system around
  boot.loader.systemd-boot.configurationLimit = 3;

  boot.initrd.availableKernelModules = [ "xhci_pci" "ehci_pci" "ahci" "usb_storage" "sd_mod" "sr_mod" "rtsx_pci_sdmmc" "bcache" ];
  boot.kernelModules = [ "kvm-intel" ];
  hardware.cpu.intel.updateMicrocode = true;

  # the hd 4000 graphics are too old for the newer intel driver
  hardware.graphics.extraPackages = [ pkgs.intel-vaapi-driver ];
  environment.sessionVariables.LIBVA_DRIVER_NAME = "i965";
  # it only decodes h264, so ask video sites for that instead of vp9 and av1
  programs.firefox.preferences = {
    "media.mediasource.vp9.enabled" = false;
    "media.av1.enabled" = false;
  };

  # the kernel refuses to start the pool while the ssd is missing. if it ever dies, start without it.
  # that is safe because the cache never holds the only copy of a file
  boot.initrd.systemd.services.start-pool-without-cache = {
    wantedBy = [ "initrd.target" ];
    unitConfig.DefaultDependencies = false;
    script = ''
      sleep 15
      for running in /sys/block/*/*/bcache/running; do
        [ "$(cat "$running")" = 1 ] || echo 1 > "$running"
      done
    '';
  };

  # one pool. the root filesystem is the hard drive, and the whole ssd is a bcache cache in front of it
  # that keeps whatever gets used most. it writes through, so a dying ssd never takes files with it
  # zstd at level one, since the old cpu has to compress every write
  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/parents-root";
      fsType = "btrfs";
      options = [ "compress=zstd:1" "noatime" ];
    };
    "/boot" = {
      device = "/dev/disk/by-label/PARENTSBOOT";
      fsType = "vfat";
      options = [ "fmask=0077" "dmask=0077" ];
    };
  };

  nixpkgs.hostPlatform = "x86_64-linux";
}
