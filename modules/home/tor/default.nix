{ pkgs, lib, ... }:
let
  sandbox = import ../../../lib/sandbox { inherit pkgs lib; };

  tor-browser = pkgs.tor-browser.override {
    extraPrefs = ''
      pref("extensions.activeThemeID", "firefox-compact-dark@mozilla.org");
    '';
  };
in
{
  home.packages = [
    (sandbox {
      name = "tor-browser";
      pkg = tor-browser;
      gui = true;
      gpu = false;
      audio = true;
      net = false; # only loopback, no route out
      rwDirs = [
        ".tor project"
        "downloads/tor"
      ];
      roPaths = [ "/run/tor/socks" ];
      env = {
        TOR_PROVIDER = "none";
        TOR_SOCKS_IPC_PATH = "/run/tor/socks/socket";
      };
    })
  ];
}
