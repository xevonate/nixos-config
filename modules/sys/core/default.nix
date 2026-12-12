{ cfg, pkgs, ... }: {
  programs.tmux = {
    enable = true;
    extraConfig = builtins.readFile ./tmux.conf;
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
  };

  security.sudo.enable = true;
  users.users.root.hashedPassword = "!";
  users.users.xevonate = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    initialPassword = "xevonate";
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

  programs.bash.interactiveShellInit = builtins.readFile ./shellInit.sh;

  environment.systemPackages = with pkgs; [
    vim
    pass

    git
    curl

    bat
    eza
    ripgrep
    fd
    fzf
    nnn

    jq
    unzip

    bitwarden-cli
    brightnessctl
    i3status
    fastfetch

    (pkgs.writeShellScriptBin "bwp-ask" (builtins.readFile ./bwp-ask.sh))
    (pkgs.writeShellScriptBin "bwp" (builtins.readFile ./bwp.sh))
  ];

  fonts.packages = with pkgs; [ dejavu_fonts ];
}
