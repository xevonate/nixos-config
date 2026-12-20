{ pkgs, lib, ... }:
let
  modules = [
    {
      name = "config";
      file = "config";
    }
    {
      name = "telescope-config";
      file = "telescope";
      plugins = with pkgs.vimPlugins; [
        plenary-nvim
        telescope-nvim
        telescope-fzf-native-nvim
      ];
    }
    {
      name = "lsp-cmp";
      file = "lsp-cmp";
      plugins = with pkgs.vimPlugins; [
        nvim-lspconfig
        nvim-cmp
        cmp-nvim-lsp
        cmp-buffer
        cmp-path
        cmp-cmdline
        luasnip
        cmp_luasnip
        friendly-snippets
        conform-nvim
        # nvim-dap
      ];
      extraPackages = with pkgs; [
        # C/C++
        clang-tools
        # Nix
        nixd
        nixfmt
        # Lua
        lua-language-server
        stylua
        # Rust
        rust-analyzer
        rustfmt
        # Python
        ruff
        # Web
        superhtml
        biome
        vscode-css-languageserver
        typescript-language-server
        # Java
        jdt-language-server
      ];
    }
    {
      name = "treesitter-ufo";
      file = "treesitter-ufo";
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
      extraPackages = [ pkgs.tree-sitter ];
    }
    {
      name = "autopairs";
      file = "autopairs";
      plugins = [ pkgs.vimPlugins.nvim-autopairs ];
    }
    {
      name = "git-signs-config";
      file = "git-signs";
      plugins = [ pkgs.vimPlugins.gitsigns-nvim ];
    }
    {
      name = "rose-pine-config";
      file = "rose-pine-config";
      plugins = [ pkgs.vimPlugins.rose-pine ];
    }
  ];
in
{
  programs.neovim = {
    enable = true;
    package = pkgs.neovim-unwrapped;
    plugins = lib.concatMap (m: m.plugins or [ ]) modules;
    extraPackages = lib.concatMap (m: m.extraPackages or [ ]) modules;
    initLua = lib.concatMapStringsSep "\n" (m: ''require("${m.name}")'') modules;
  };

  xdg.configFile = lib.listToAttrs (
    map (m: {
      name = "nvim/lua/${m.name}.lua";
      value.source = pkgs.writeText "${m.name}.lua" (builtins.readFile (./lua + "/${m.file}.lua"));
    }) modules
  );
}
