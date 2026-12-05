{ ... }:
{
  imports = [
    ./hardware-configuration.nix
  ];

  nixpkgs.config.allowUnfree = true;

  boot.loader.timeout = 10;
  boot.loader.grub = {
    device = "/dev/sda";
    #gfxmodeBios = "1366x768";
    default = 0;
  };

  networking.hostName = "skylake";
  console.keyMap = "de-latin1";

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  system.stateVersion = "26.11";
}
