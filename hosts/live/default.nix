{ ... }:
{
  imports = [
    ../common.nix
    # te same sterowniki "na każdy komputer" co dysk na kablu
    ../fuji/hardware-configuration.nix
  ];

  networking.hostName = "live";

  # moduł obrazu ISO dokłada mkHost, bo host ma isoOnly = true w flake.nix
  # start z pendrive'a/dysku po `dd`, w trybie BIOS i UEFI
  isoImage = {
    makeUsbBootable = true;
    makeEfiBootable = true;
  };
}
