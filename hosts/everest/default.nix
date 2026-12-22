{ ... }:
{
  imports = [
    ../common.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "everest";
  boot.loader.grub.device = "/dev/sda";
  boot.loader.grub.gfxmodeBios = "1366x768";
}
