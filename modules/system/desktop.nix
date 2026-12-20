{
  cfg,
  pkgs,
  lib,
  ...
}:
let
  tuigreet = "${pkgs.tuigreet}/bin/tuigreet";
in
{
  security.rtkit.enable = true;
  services.speechd.enable = false;
  security.pam.services.swaylock = { }; # required by swaylock (see assertion in ../user)

  environment.systemPackages = with pkgs; [
    pulsemixer
    pipewire.jack
  ];
  environment.etc."sway/platform.conf".text = ''
    input type:keyboard {
      xkb_layout "${cfg.keyboard.layout}"
      xkb_options "compose:${cfg.keyboard.compose}"
    }
  '';

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config = {
      common.default = [ "gtk" ];
      sway.default = lib.mkForce [
        "wlr"
        "gtk"
      ];
    };
  };

  services.greetd = {
    enable = true;
    settings.default_session = {
      user = "greeter";
      command = "${tuigreet} --time --remember --background matrix --cmd sway";
    };
  };

  systemd.services.greetd.serviceConfig = {
    Type = "idle";
    StandardInput = "tty";
    StandardOutput = "tty";
    StandardError = "journal";
    TTYReset = "true";
    TTYVHangup = "true";
    TTYVTDisallocate = true;
  };
}
