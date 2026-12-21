{
  nixpkgs,
  home-manager,
  microvm,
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
      ++ optionalModule "desktopEnv" ../modules/home/sway
      ++ optionalModule "office" ../modules/home/office
      ++ optionalModule "emulation" ../modules/home/emulation.nix
      ++ optionalModule "qutebrowser" ../modules/home/qutebrowser
      ++ optionalModule "tor" ../modules/home/tor;
    }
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
