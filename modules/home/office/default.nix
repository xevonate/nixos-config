{ pkgs, lib, ... }:
let
  sandbox = import ../../../lib/sandbox { inherit pkgs lib; };
in
{
  home.packages = [
    # untrusted documents: no network, only documents and downloads
    (sandbox {
      name = "libreoffice";
      pkg = pkgs.libreoffice;
      gui = true;
      rwDirs = [
        "documents"
        "downloads"
        ".config/libreoffice"
        ".cache/libreoffice"
      ];
    })

    # player: audio and GPU, media read-only, no network
    # (add net = true to play network streams)
    (sandbox {
      name = "vlc";
      pkg = pkgs.vlc;
      gui = true;
      audio = true;
      roDirs = [
        "videos"
        "music"
        "downloads"
      ];
      rwDirs = [
        ".config/vlc"
        ".local/share/vlc"
        ".cache/vlc"
      ];
    })

    # image editor: no network, only pictures and downloads
    (sandbox {
      name = "pinta";
      pkg = pkgs.pinta;
      gui = true;
      rwDirs = [
        "pictures"
        "downloads"
        ".config/Pinta"
      ];
    })

    (sandbox {
      name = "obsidian";
      pkg = pkgs.obsidian;
      gui = true;
      rwDirs = [
        "downloads"
        "documents"
        ".config/obsidian"
      ];
    })

    (sandbox {
      name = "mullvad-browser";
      pkg = pkgs.mullvad-browser.override {
        extraPrefs = ''
          pref("extensions.activeThemeID", "firefox-compact-dark@mozilla.org");
        '';
      };

      tools = [
        pkgs.nnn
      ]; # external file chooser
      gui = true;
      audio = true;
      net = true;
      rwDirs = [
        "downloads"
        ".mullvad-browser"
        ".cache/mullvad/mullvad-browser"
      ];
    })

    (sandbox {
      name = "firefox";
      pkg = pkgs.firefox.override {
        extraPrefs = ''
          pref("extensions.activeThemeID", "firefox-compact-dark@mozilla.org");
        '';
      };

      tools = [
        pkgs.nnn
      ]; # external file chooser
      gui = true;
      audio = true;
      net = true;
      rwDirs = [
        "downloads"
        ".config/mozilla"
        ".cache/mozilla"
      ];
    })

  ];
}
