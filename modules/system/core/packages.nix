{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    vim
    dmidecode
    mkpasswd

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

    tcpdump
    brightnessctl
    i3status
    fastfetch
  ];

  # drop perl from the NixOS defaults (perl, rsync, strace)
  environment.defaultPackages = with pkgs; [
    rsync
    strace
  ];
  programs.nano.enable = false;

  fonts.packages = with pkgs; [
    dejavu_fonts
    nerd-fonts.jetbrains-mono
  ];
}
