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
    disko = {
      url = "github:nix-community/disko/latest";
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
      disko,
      wallpapers,
      ...
    }:
    let
      mkHost = import ./lib/mkHost.nix {
        inherit
          nixpkgs
          home-manager
          microvm
          disko
          ;
      };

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
          name = "everest";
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
          name = "k2";
          hostCfg = ./hosts/k2;
          keyboard = {
            layout = "de";
            compose = "rctrl";
            console = "de-latin1";
          };
          desktopEnv.wallpaper = "${wallpapers}/manga/K2.jpeg";
        };

        fuji = host {
          name = "fuji";
          hostCfg = ./hosts/fuji;
          disko = {
            enable = true;
            device = "/dev/disk/by-id/ata-HITACHI_HTS725016A9A364_100411PCEB04VNGJLTGC";
          };
          keyboard = {
            layout = "pl";
            compose = "ralt";
            console = "pl";
          };
          desktopEnv.wallpaper = "${wallpapers}/manga/the-world-of-the-stars-and-stripes.jpeg";
        };

        rainier = host {
          name = "rainier";
          hostCfg = ./hosts/live;
          isoOnly = true;
          keyboard = {
            layout = "pl";
            compose = "ralt";
            console = "pl";
          };
          desktopEnv.wallpaper = "${wallpapers}/manga/think-only-about-your-art.png";
        };
      };
    };
}
