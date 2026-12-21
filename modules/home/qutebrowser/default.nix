{ pkgs, lib, ... }:
let
  sandbox = import ../../../lib/sandbox { inherit pkgs lib; };
in
{
  home.packages = [
    (sandbox {
      name = "qutebrowser";
      pkg = pkgs.qutebrowser;
      args = [
        "--config-py"
        "${./qutebrowser.py}"
      ];
      tools = [
        pkgs.alacritty
        pkgs.nnn
      ]; # external file chooser
      gui = true;
      audio = true;
      net = true;
      rwDirs = [
        "downloads"
        ".config/qutebrowser"
        ".local/share/qutebrowser"
        ".cache/qutebrowser"
      ];
    })
  ];
}
