{ ... }:
{
  imports = [
    ../common.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "rainier";

  isoImage = {
    makeUsbBootable = true;
    makeEfiBootable = true;
    squashfsCompression = "xz -Xdict-size 100% -Xbcj x86";
    appendToMenuLabel = " rainier";
  };

  boot.kernelParams = [ "copytoram" ];
}
