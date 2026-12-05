{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs, ... }: {
    nixosConfigurations.installer = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      modules = [
        "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"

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
    };
  };
}
