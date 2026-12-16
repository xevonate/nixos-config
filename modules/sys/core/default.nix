{ cfg, pkgs, ... }: {

  programs.tmux = {
    enable = true;
    extraConfig = builtins.readFile ./tmux.conf;
  };

  security.apparmor.enable = true;
  security.protectKernelImage = true;
  security.forcePageTableIsolation = true;
  security.allowUserNamespaces = true;

  boot.kernelParams = [
    "slab_nomerge"
    "page_poison=1"
    "page_alloc.shuffle=1"
    "debugfs=off"
  ];

  boot.kernel.sysctl = {
    "kernel.kptr_restrict" = 2;
    "kernel.dmesg_restrict" = 1;
    "kernel.ftrace_enabled" = false;
    "kernel.io_uring_disabled" = 2;

    "net.ipv4.conf.all.rp_filter" = 1;
    "net.ipv4.conf.default.rp_filter" = 1;

    "net.ipv4.conf.all.accept_redirects" = 0;
    "net.ipv4.conf.default.accept_redirects" = 0;
    "net.ipv4.conf.all.send_redirects" = 0;
    "net.ipv4.conf.default.send_redirects" = 0;

    "net.ipv4.icmp_echo_ignore_broadcasts" = 1;
  };

  systemd.services.gpu-worker.serviceConfig = {
    PrivateDevices = false;

    DevicePolicy = "closed";

    DeviceAllow = [
      "/dev/dri/renderD128 rw"
    ];

    NoNewPrivileges = true;
    ProtectSystem = "strict";
    ProtectHome = true;
    PrivateTmp = true;
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    sandbox = true;
    allowed-users = [ "@wheel" ];
  };

  security.sudo.enable = true;
  security.loginDefs.settings.ENCRYPT_METHOD = "YESCRYPT";

  security.pam.enable = true;
  security.pam.enableLegacySettings = true;

  users.users.root.hashedPassword = "!";
  security.sudo.wheelNeedsPassword = true;
  security.sudo.extraConfig = ''
    Defaults timestamp_timeout=2
  '';

  users.users.xevonate = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    initialHashedPassword = "$y$j9T$2Igq.QWzBku4/O3zz/TN6.$LptMqM0qtanX9MULJ7YMxgUYLT5KhYWVnUURK/AsUrC";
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
    dmidecode
    libxcrypt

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
