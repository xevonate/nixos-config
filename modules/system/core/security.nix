{ ... }:
{
  security.protectKernelImage = true;
  security.forcePageTableIsolation = true;
  security.allowUserNamespaces = true;

  boot.kernelParams = [
    "slab_nomerge"
    "init_on_alloc=1"
    "init_on_free=1"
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

  security.sudo.enable = true;
  security.loginDefs.settings.ENCRYPT_METHOD = "YESCRYPT";
  security.pam.enable = true;
  security.pam.enableLegacySettings = true;
  security.sudo.wheelNeedsPassword = true;

  security.sudo.extraConfig = ''
    Defaults timestamp_timeout=2
  '';
}
