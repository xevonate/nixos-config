{ pkgs, ... }: {

  extraPackages = with pkgs; [
    clang-tools
    nixd
    nixfmt
    lua-language-server
    stylua
    rust-analyzer  
    rustfmt
    pyright            
    jdt-language-server
  ];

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

    # nvim-dap
  ];

  name = "lsp-cmp";
  lua = builtins.readFile ../lua/lsp-cmp.lua;
}
