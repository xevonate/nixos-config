{ pkgs, ... }: {
  plugins = with pkgs.vimPlugins; [
    nvim-autopairs
  ];
  name = "autopairs";
  lua = builtins.readFile ../lua/autopairs.lua;
}
