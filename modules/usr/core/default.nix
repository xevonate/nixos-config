{ cfg, pkgs, ... }:
let
  home = "/home/xevonate";
in
{
  home.username = "xevonate";
  home.homeDirectory = home;
  home.stateVersion = cfg.homeStateVersion;

  imports = [
    #../kitty
    ../alacritty
    ../qutebrowser
    ../nvim
  ];

  home.packages = with pkgs; [
    feh
    vlc
    qemu

    bombadillo
    amfora
    firefox

    aseprite
    pinta

    ffmpeg
    wine
    obexftp
    btop
    glances

    file
    xorriso
    libreoffice
  ];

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
