{ pkgs, ... }: {
  plugins = with pkgs.vimPlugins; [
    gitsigns-nvim
  ];
  name = "git-signs-config";
  lua = builtins.readFile ../lua/git-signs.lua;
}
