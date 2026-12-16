{ cfg, pkgs, ... }:
let
  home = "/home/xevonate";
in
{
  home.username = "xevonate";
  home.homeDirectory = home;
  home.stateVersion = cfg.homeStateVersion;

  imports = [
    ../alacritty
    ../nvim
  ];

  home.packages =
    with pkgs;
    [
      wine
      qemu
      w3m
      amfora

      (pkgs.lagrange.overrideAttrs (old: {
        pname = "lagrange-tui-custom";
        cmakeFlags = (old.cmakeFlags or [ ]) ++ [ "-DTUI=YES" ];
        buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.ncurses ];
      }))

      feh
      ffmpeg
      btop

      file
      xorriso
    ]
    ++ (
      if ((cfg.desktopEnv.officeApps or false) && (cfg.desktopEnv.enable or false)) then
        [
          libreoffice
          vlc
          pinta
          firefox
        ]
      else
        [ ]
    );

  programs.git = {
    enable = true;
    settings = {
      user.name = "xevonate";
      user.email = "99091919+xevonate@users.noreply.github.com";
      pull.rebase = true;
    };
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;

    desktop = "${home}/desktop";
    documents = "${home}/documents";
    download = "${home}/downloads";
    music = "${home}/music";
    pictures = "${home}/pictures";
    projects = "${home}/projects";
    publicShare = "${home}/public";
    templates = "${home}/templates";
    videos = "${home}/videos";
  };
}
