{ ... }:
{
  nixpkgs.config.allowUnfree = true;

  boot.loader.timeout = 10;
  boot.loader.grub = {
    device = "/dev/sda";
    default = 0;
  };

  hardware.graphics.enable = true;

  system.stateVersion = "26.11";
}
