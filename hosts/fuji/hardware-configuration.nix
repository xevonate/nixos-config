{ lib, ... }:
{
  # USB/UAS, SATA, NVMe, RAID, vm-s etc. in initrd
  hardware.enableAllHardware = true;
  hardware.enableRedistributableFirmware = true;

  boot.initrd.availableKernelModules = [
    "usb_storage"
    "uas"
    "sd_mod"
  ];

  hardware.cpu.intel.updateMicrocode = true;
  hardware.cpu.amd.updateMicrocode = true;
  boot.kernelModules = [
    "kvm-intel"
    "kvm-amd"
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
