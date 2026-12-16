{
  description = "NixOS config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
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
      sops-nix,
      wallpapers,
      ...
    }:
    let
      mkHost = import ./mkHost { inherit nixpkgs home-manager; };
    in
    {
      nixosConfigurations.installer = import ./mkInstaller { inherit nixpkgs; };

      nixosConfigurations.everest = mkHost {
        hostCfg = ./hosts/everest/configuration.nix;
        keyboard = {
          layout = "gb";
          compose = "ralt";
        };
        homeStateVersion = "26.11";
        networking.enable = true;
        desktopEnv.enable = true;
        desktopEnv.wallpaper = "${wallpapers}/manga/the-strongest.jpeg";
        desktopEnv.officeApps = true;
        bw.enable = true;
        tlp.enable = true;
        qutebrowser.enable = true;
        bluetooth.enable = true;
        steam.enable = true;
      };

      nixosConfigurations.k2 = mkHost {
        hostCfg = ./hosts/k2/configuration.nix;
        keyboard = {
          layout = "de";
          compose = "rctrl";
        };
        homeStateVersion = "26.11";
        networking.enable = true;
        bluetooth.enable = true;
        desktopEnv.enable = true;
        desktopEnv.wallpaper = "${wallpapers}/manga/K2.jpeg";
        bw.enable = true;
        tlp.enable = true;
        qutebrowser.enable = true;
      };
    };
}
