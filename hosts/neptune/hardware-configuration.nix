{
  config,
  lib,
  modulesPath,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  # Bootloader
  boot.loader.limine.enable = true;
  boot.loader.limine.secureBoot = {
    enable = true;
    autoGenerateKeys = true;
    autoEnrollKeys.enable = true;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "ahci"
    "usbhid"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  boot.tmp.cleanOnBoot = true;
  boot.initrd.luks.devices."nixos".device = "/dev/disk/by-uuid/ebba8df2-74ac-4562-b8da-654107b39933";

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/94fb701d-fe47-424c-b3c6-b3d4555db96a";
    fsType = "btrfs";
    options = [
      "subvol=root"
      "compress=zstd"
      "noatime"
    ];
  };

  fileSystems."/home" = {
    device = "/dev/disk/by-uuid/94fb701d-fe47-424c-b3c6-b3d4555db96a";
    fsType = "btrfs";
    options = [
      "subvol=home"
      "compress=zstd"
      "noatime"
    ];
  };

  fileSystems."/nix" = {
    device = "/dev/disk/by-uuid/94fb701d-fe47-424c-b3c6-b3d4555db96a";
    fsType = "btrfs";
    options = [
      "subvol=nix"
      "compress=zstd"
      "noatime"
    ];
  };

  fileSystems."/var/log" = {
    device = "/dev/disk/by-uuid/94fb701d-fe47-424c-b3c6-b3d4555db96a";
    fsType = "btrfs";
    options = [
      "subvol=log"
      "compress=zstd"
      "noatime"
    ];
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/C3B5-4180";
    fsType = "vfat";
    options = [
      "fmask=0022"
      "dmask=0022"
    ];
  };

  fileSystems."/mnt/local/SteamNVMe" = {
    device = "/dev/disk/by-uuid/2933148f-49ac-b001-312e-2824a85ad8e6";
    fsType = "btrfs";
    options = [
      "rw"
      "noatime"
      "compress=zstd:1"
      "nofail"
    ];
  };

  fileSystems."/mnt/local/SteamRAID" = {
    device = "/dev/disk/by-uuid/5cc58dd2-5a50-493f-a8a6-8fdf3b0e635b";
    fsType = "btrfs";
    options = [
      "rw"
      "noatime"
      "compress=zstd:1"
      "space_cache=v2"
      "ssd"
      "discard=async"
      "nofail"
    ];
  };

  fileSystems."/mnt/nfs/SteamNAS" = {
    device = "oms:/zpool1/steamgames";
    fsType = "nfs4";
    options = [
      "x-systemd.automount"
      "noauto"
      "_netdev"
    ];
  };

  zramSwap.enable = true;
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 64 * 1024; # RAM Size in GB
    }
  ];
  # https://nixos.wiki/wiki/Hibernation
  # BTRFS: sudo btrfs inspect-internal map-swapfile -r /var/lib/swapfile
  boot.kernelParams = [ "resume_offset=70795448" ];
  boot.resumeDevice = "/dev/disk/by-uuid/94fb701d-fe47-424c-b3c6-b3d4555db96a";
  features.linux.powerManagement.enable = true;

  networking.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
