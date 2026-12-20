{ cfg, pkgs, ... }:
{
  wayland.windowManager.sway = {
    enable = true;
    config = null;
    checkConfig = false;
    extraConfig = builtins.concatStringsSep "\n" [
      ''include /etc/sway/platform.conf''
      (builtins.readFile ./ui_sway.conf)
      (builtins.readFile ./binds_sway.conf)
    ];
    wrapperFeatures.gtk = true;
  };

  home.packages = with pkgs; [
    swaylock-effects
    swayidle
    swaybg
    i3status
    wmenu
    grim
    slurp
    wl-clipboard
    adwaita-icon-theme
    pinentry-dmenu
    (pkgs.writeShellScriptBin "exec-swaylock" (builtins.readFile ./exec-swaylock.sh))
  ];

  home.file.".config/sway/wallpaper".source = cfg.desktopEnv.wallpaper;
}
