{ ... }: {
  services.ssh-agent.enable = true;

  home.file.".ssh/config".source = ./ssh-agent.conf;
}
