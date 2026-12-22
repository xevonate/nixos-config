{ ... }:
{
  nixpkgs.config.allowUnfree = true;

  boot.loader.timeout = 10;
  # grub.device ustawia każdy host osobno (fuji dostaje go z disko)
  boot.loader.grub.default = 0;

  hardware.graphics.enable = true;

  system.stateVersion = "26.11";
}
