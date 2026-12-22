{ ... }:
{
  imports = [
    ../common.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "k2";
  boot.loader.grub.device = "/dev/sda";
}
