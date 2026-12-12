{ ... }: {
  programs.qutebrowser = {
    enable = true;
    extraConfig = builtins.readFile ./qutebrowser.py;
  };

  xdg.dataFile."qutebrowser/userscripts/bwp-fill" = {
    source = ./bwp-fill;
    executable = true;
  };
}
