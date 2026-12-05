{ pkgs, ... }: {
  plugins = with pkgs.vimPlugins; [
    rose-pine
  ];
  name = "rose-pine-config";
  lua = builtins.readFile ../lua/rose-pine-config.lua;
}
