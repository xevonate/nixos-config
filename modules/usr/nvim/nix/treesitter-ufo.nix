{ pkgs, ... }: {
  extraPackages = with pkgs; [
    tree-sitter
  ];

  plugins = with pkgs.vimPlugins; [
    (nvim-treesitter.withPlugins (p: [
      p.c
      p.cpp
      p.nix
      p.lua
      p.vim
      p.vimdoc
      p.bash
      p.rust
      p.java
      p.python
      p.markdown
    ]))
    promise-async
    nvim-ufo

  ];
  name = "treesitter-ufo";
  lua = builtins.readFile ../lua/treesitter-ufo.lua;
}
