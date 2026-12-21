{
  description = "NixOS config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wallpapers = {
      url = "github:rose-pine/wallpapers";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      microvm,
      wallpapers,
      ...
    }:
    let
      mkHost = import ./lib/mkHost.nix { inherit nixpkgs home-manager microvm; };

      # settings shared by all hosts
      common = {
        homeStateVersion = "26.11";
        networking.enable = true;
        bluetooth.enable = true;
        desktopEnv.enable = true;
        bw.enable = true;
        emulation.enable = true;
        wine.enable = true;
        microvm.enable = true;
        tlp.enable = true;
        qutebrowser.enable = true;
        tor.enable = true;
      };

      host = settings: mkHost (nixpkgs.lib.recursiveUpdate common settings);
    in
    {
      nixosConfigurations = {
        installer = import ./lib/installer.nix { inherit nixpkgs; };

        everest = host {
          hostCfg = ./hosts/everest;
          keyboard = {
            layout = "gb";
            compose = "ralt";
            console = "uk";
          };
          desktopEnv.wallpaper = "${wallpapers}/manga/the-strongest.jpeg";
          office.enable = true;
        };

        k2 = host {
          hostCfg = ./hosts/k2;
          keyboard = {
            layout = "de";
            compose = "rctrl";
            console = "de-latin1";
          };
          desktopEnv.wallpaper = "${wallpapers}/manga/K2.jpeg";
        };
      };
    };
}
