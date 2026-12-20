{ pkgs, ... }: {
  networking.useDHCP = false;
  networking.usePredictableInterfaceNames = true;
  networking.nftables.enable = true;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ ];
    allowedUDPPorts = [ ];
    allowPing = false;
  };

  networking.networkmanager = {
    enable = true;
    dns = "none";

    wifi.macAddress = "random";
    ethernet.macAddress = "random";

    settings.connection."ipv6.ip6-privacy" = 2;
    settings.ipv4."dhcp-send-hostname" = false;
  };

  networking.modemmanager.enable = false; # no LTE modem

  networking.resolvconf.enable = false;

  environment.etc."resolv.conf".text = ''
    nameserver 127.0.0.1
  '';

  networking.nameservers = [ "127.0.0.1" ];

  services.dnscrypt-proxy = {
    enable = true;

    settings = {
      listen_addresses = [ "127.0.0.1:53" ];

      ipv6_servers = true;
      require_dnssec = true;
      require_nolog = true;

      server_names = [
        "cloudflare"
        "quad9-dnscrypt-ip4-filter-pri"
      ];
    };
  };

  environment.systemPackages = with pkgs; [ dnsutils ];
}
