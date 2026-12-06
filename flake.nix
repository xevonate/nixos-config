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
  };

  outputs = { nixpkgs, home-manager, sops-nix, ... }:
  let
    mkHost = import ./factory { inherit nixpkgs home-manager; };
  in {
    nixosConfigurations.installer = import ./mkInstaller { inherit nixpkgs; };

    nixosConfigurations.everest = mkHost {
      hostCfg = ./hosts/everest/configuration.nix;
      keyboard = { layout = "gb"; compose = "ralt"; };
      homeStateVersion  = "26.11";
      networking.enable = true;
      desktopEnv.enable = true;
      bw.enable   = true;
      tlp.enable   = true;
      sshAgent.enable = true;
      steam.enable = true;
    };

    nixosConfigurations.skylake = mkHost {
      hostCfg = ./hosts/skylake/configuration.nix;
      keyboard = { layout = "de"; compose = "rctrl"; };
      homeStateVersion  = "26.11";
      networking.enable = true;
      desktopEnv.enable = true;
      bw.enable = true;
      tlp.enable = true;
      sshAgent.enable = true;
    };

  };
}
