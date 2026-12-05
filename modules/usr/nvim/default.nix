{ pkgs, lib, ... }:
let
  # Each ./nix/<name>.nix returns { name, lua, plugins ? [], extraPackages ? [] }
  # `name` decides how require imports the file (-> require("<name>"))
  modules = map (f: import (./nix + "/${f}.nix") { inherit pkgs; }) [
    "config"
    "telescope"
    "lsp-cmp"
    "treesitter-ufo"
    "autopairs"
    "git-signs"
    "rose-pine"
  ];
in
{
  programs.neovim = {
    enable = true;
    package = pkgs.neovim-unwrapped;
    plugins = lib.concatMap (m: m.plugins or [ ]) modules;
    extraPackages = lib.concatMap (m: m.extraPackages or [ ]) modules;
    initLua = lib.concatStringsSep "\n" (map (m: ''require("${m.name}")'') modules);
  };

  xdg.configFile = lib.listToAttrs (map (m: {
    name = "nvim/lua/${m.name}.lua";
    value.source = pkgs.writeText "${m.name}.lua" m.lua;
  }) modules);
}
