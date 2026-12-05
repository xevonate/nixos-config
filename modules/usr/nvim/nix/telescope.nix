{ pkgs, ... }: {
  plugins = with pkgs.vimPlugins; [
    plenary-nvim
    telescope-nvim
    telescope-fzf-native-nvim
  ];
  name = "telescope-config";
  lua = builtins.readFile ../lua/telescope.lua;
}
