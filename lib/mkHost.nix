{
  nixpkgs,
  home-manager,
  microvm,
  disko,
  ...
}:
cfg:
let
  inherit (nixpkgs) lib;

  # include the module only when the host sets cfg.<name>.enable
  optionalModule = name: path: lib.optional (cfg.${name}.enable or false) path;
in
lib.nixosSystem {
  specialArgs = { inherit cfg microvm; };

  modules = [
    cfg.hostCfg
    ../modules/system/core
    home-manager.nixosModules.home-manager
    {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.extraSpecialArgs = { inherit cfg; };
      home-manager.users.xevonate.imports = [
        ../modules/home/core.nix
      ]
      ++ optionalModule "nvim" ../modules/home/neovim
      ++ optionalModule "desktopEnv" ../modules/home/sway
      ++ optionalModule "office" ../modules/home/office
      ++ optionalModule "emulation" ../modules/home/emulation.nix
      ++ optionalModule "qutebrowser" ../modules/home/qutebrowser
      ++ optionalModule "tor" ../modules/home/tor;
    }
  ]
  # isoOnly: host istnieje tylko jako obraz ISO
  # (/nix/store w squashfs, root w RAM); instalacji na dysk nie ma
  ++ lib.optionals (cfg.isoOnly or false) [
    "${nixpkgs}/nixos/modules/installer/cd-dvd/iso-image.nix"
    {
      assertions = [
        {
          assertion = !(cfg.disko.enable or false);
          message = "${cfg.name}: isoOnly nie łączy się z disko.enable";
        }
      ];

      # pendrive dla `nrbld -i`; pusty = wybór z listy podłączonych dysków USB
      system.build.isoDevice = cfg.isoDevice or "";
    }
  ]
  ++ lib.optionals (cfg.disko.enable or false) [
    disko.nixosModules.disko
    ../lib/mkDisk.nix
  ]
  ++ optionalModule "bw" ../modules/system/bw
  ++ optionalModule "bluetooth" ../modules/system/bluetooth.nix
  ++ optionalModule "networking" ../modules/system/networking.nix
  ++ optionalModule "desktopEnv" ../modules/system/desktop.nix
  ++ optionalModule "tlp" ../modules/system/tlp.nix
  ++ optionalModule "steam" ../modules/system/steam.nix
  ++ optionalModule "wine" ../modules/system/wine.nix
  ++ optionalModule "microvm" ../modules/system/microvm
  ++ optionalModule "tor" ../modules/system/tor;
}
