# nixos-config

    flake.nix          hosts and enabled modules
    lib/               mkHost, installer image, sandbox (bubblewrap)
    hosts/common.nix   settings shared by all machines
    hosts/<host>/      per-host differences and hardware-configuration
    modules/system/    NixOS modules
    modules/home/      home-manager modules

Rebuild: `nrbld -h`

Sandboxed apps (`lib/sandbox.nix`): qutebrowser, libreoffice, vlc,
pinta, imv, w3m, amfora. Each runs in bubblewrap with a read-only /nix/store, an empty $HOME and only the
directories listed in its module.
