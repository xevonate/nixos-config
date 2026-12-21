{
  cfg,
  pkgs,
  lib,
  ...
}:
let
  home = "/home/xevonate";
  sandbox = import ../../lib/sandbox { inherit pkgs lib; };
in
{
  home.username = "xevonate";
  home.homeDirectory = home;
  home.stateVersion = cfg.homeStateVersion;

  imports = [
    ./alacritty
    ./neovim
  ];

  home.packages = with pkgs; [
    ffmpeg
    btop
    file
    xorriso

    # image viewer: no network, pictures and downloads read-only
    (sandbox {
      name = "imv";
      pkg = pkgs.imv;
      gui = true;
      roDirs = [
        "pictures"
        "downloads"
      ];
    })

    # terminal browsers: network, own config, downloads only
    (sandbox {
      name = "w3m";
      pkg = pkgs.w3m;
      tui = true;
      net = true;
      rwDirs = [
        "downloads"
        ".w3m"
      ];
    })
    (sandbox {
      name = "amfora";
      pkg = pkgs.amfora;
      tui = true;
      net = true;
      rwDirs = [
        "downloads"
        ".config/amfora"
        ".local/share/amfora"
      ];
    })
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
