{ cfg, pkgs, ... }:
{
  console.keyMap = cfg.keyboard.console;
  programs.tmux = {
    enable = true;
    extraConfig = builtins.readFile ./scripts/tmux.conf;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
    pinentryPackage = pkgs.pinentry-tty;
    settings.default-cache-ttl = 600;
  };

  time.timeZone = "Europe/Warsaw";
  i18n.defaultLocale = "en_GB.UTF-8";
  programs.bash.interactiveShellInit = builtins.readFile ./scripts/shellInit.sh;
}
