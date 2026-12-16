{ nixpkgs, home-manager }:
cfg:
let
  inherit (nixpkgs) lib;
in
lib.nixosSystem {
  specialArgs = { inherit cfg; };

  modules = [
    cfg.hostCfg
    ../modules/sys/core
    home-manager.nixosModules.home-manager
    {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.extraSpecialArgs = { inherit cfg; };
      home-manager.users.xevonate.imports = [
        ../modules/usr/core
      ]
      ++ lib.optional (cfg.desktopEnv.enable or false) ../modules/usr/desktopEnv
      ++ lib.optional (cfg.bw.enable or false) ../modules/usr/bw
      ++ lib.optional (cfg.sshAgent.enable or false) ../modules/usr/sshAgent
      ++ lib.optional (cfg.qutebrowser.enable or false) ../modules/usr/qutebrowser;
    }
  ]
  ++ lib.optional (cfg.bluetooth.enable or false) ../modules/sys/bluetooth
  ++ lib.optional (cfg.networking.enable or false) ../modules/sys/networking
  ++ lib.optional (cfg.desktopEnv.enable or false) ../modules/sys/desktopEnv
  ++ lib.optional (cfg.tlp.enable or false) ../modules/sys/tlp
  ++ lib.optional (cfg.steam.enable or false) ../modules/sys/steam;
}
