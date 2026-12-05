{ ... }: {
  programs.qutebrowser = {
    enable = true;
    extraConfig = builtins.readFile ./qutebrowser.conf;
  };

  xdg.dataFile."qutebrowser/userscripts/bwp-fill" = {
    source = ./bwp-fill;
    executable = true;
  };
}
