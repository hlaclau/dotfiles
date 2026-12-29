# PLACEHOLDER. Replace "/" and "/boot" by running `nixos-generate-config --root /mnt`
# in the installer and copying its fileSystems for those two mounts here.
# /home is the existing btrfs partition (label "home") and must never be formatted.
{ lib, ... }:
{
  boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "usbhid" "usb_storage" "sd_mod" ];
  boot.kernelModules = [ "kvm-intel" ];
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  # TODO from nixos-generate-config (new filesystem UUIDs after formatting):
  fileSystems."/" = { device = "/dev/disk/by-label/nixos"; fsType = "btrfs"; };
  fileSystems."/boot" = { device = "/dev/disk/by-label/NIXBOOT"; fsType = "vfat"; options = [ "fmask=0022" "dmask=0022" ]; };

  # Existing data partition: mounted by UUID, never reformatted.
  fileSystems."/home" = {
    device = "/dev/disk/by-uuid/2ee05411-15e3-48fe-a8a4-4193275c574f";
    fsType = "btrfs";
    options = [ "noatime" "compress=zstd:1" "ssd" "discard=async" ];
  };

  # Windows partition ("Uika"), read-only. nofail: boot goes on if it can't be mounted.
  fileSystems."/mnt/windows" = {
    device = "/dev/disk/by-uuid/D8BA24CABA24A6CA";
    fsType = "ntfs3";
    options = [ "ro" "uid=1000" "gid=1000" "nofail" ];
  };
}
