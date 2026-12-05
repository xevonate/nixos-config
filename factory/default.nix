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
      ++ lib.optional cfg.desktopEnv.enable ../modules/usr/desktopEnv
      ++ lib.optional cfg.bw.enable ../modules/usr/bw
      ++ lib.optional cfg.sshAgent.enable ../modules/usr/sshAgent;
    }
  ]
  ++ lib.optional cfg.networking.enable ../modules/sys/networking
  ++ lib.optional cfg.desktopEnv.enable ../modules/sys/desktopEnv
  ++ lib.optional cfg.tlp.enable ../modules/sys/tlp
  ++ lib.optional cfg.steam.enable ../modules/sys/steam;
}
