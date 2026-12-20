{ pkgs, ... }:
{
  # wine (32-bit build) needs 32-bit graphics and audio libraries
  environment.systemPackages = [ pkgs.wine ];
  hardware.graphics.enable32Bit = true;
  services.pipewire.alsa.support32Bit = true;
}
