{ ... }: {
  services.tor = {
    enable = true;
    client = {
      enable = true;
      # Replaces the default 127.0.0.1:9050: SOCKS only on a unix socket.
      # This option does not turn boolean attributes into flags, hence the explicit list.
      socksListenAddress = {
        unix = "/run/tor/socks/socket";
        flags = [ "GroupWritable" ];
      };
    };
    # controlSocket.enable stays false: the control port exposes the real IP
    # (GETINFO address) and lets the client reconfigure tor.
  };

  # A separate directory, so the browser gets only the SOCKS socket and never
  # sees /run/tor/control, even if the control socket is enabled one day.
  # Mode 0710 group tor, like the rest of RuntimeDirectory in the module.
  systemd.services.tor.serviceConfig.RuntimeDirectory = [ "tor/socks" ];
}
