{ ... }:
{
  services.openssh = {
    enable = true;
    openFirewall = false; # port 22 is opened below, without the microVM taps
    settings = {
      PasswordAuthentication = true; # TODO: login only via ssh keys
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ "xevonate" ];
    };
  };

  # microVM guests may only reach DNS on the host
  networking.firewall.extraInputRules = ''
    iifname != "vm-*" tcp dport 22 accept
  '';

  users.users.xevonate.openssh.authorizedKeys.keys = [
  ];
}
