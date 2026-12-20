{ nixpkgs, ... }:
nixpkgs.lib.nixosSystem {
  system = "x86_64-linux";

  modules = [
    ({ pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        vim
        tmux
        git
        coreutils
        pciutils
        usbutils
        ripgrep
        bat
        fd
        fzf
        htop
        util-linux
        e2fsprogs
        btrfs-progs
        lvm2
        cryptsetup
      ];
    })
  ];
}
