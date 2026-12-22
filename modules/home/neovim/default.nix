{
  cfg,
  pkgs,
  lib,
  ...
}:
let
  all = cfg.nvim.all or false;

  # names chosen in cfg.nvim.<option>, or every known one with nvim.all;
  # typos and lists that nvim.all would ignore are errors
  choose =
    option: known:
    let
      names = cfg.nvim.${option} or [ ];
      unknown = lib.subtractLists known names;
    in
    lib.throwIf (all && cfg.nvim ? ${option})
      "${cfg.name}: nvim.${option} has no effect with nvim.all = true, set nvim.all = false"
      (
        lib.throwIf (unknown != [ ])
          "${cfg.name}: nvim.${option}: unknown ${toString unknown} (available: ${toString known})"
          (if all then known else names)
      );

  # names for cfg.nvim.languages
  languages = with pkgs; {
    c = [ clang-tools ];
    nix = [
      nixd
      nixfmt
    ];
    lua = [
      lua-language-server
      stylua
    ];
    rust = [
      rust-analyzer
      rustfmt
    ];
    python = [ ruff ];
    web = [
      superhtml
      biome
      vscode-css-languageserver
      typescript-language-server
    ];
    java = [ jdt-language-server ];
  };

  # `plugin` is the name for cfg.nvim.plugins; entries without it are always loaded
  allModules = [
    {
      name = "config";
      file = "config";
    }
    {
      plugin = "telescope";
      name = "telescope-config";
      file = "telescope";
      plugins = with pkgs.vimPlugins; [
        plenary-nvim
        telescope-nvim
        telescope-fzf-native-nvim
      ];
    }
    {
      plugin = "lsp";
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
      extraPackages = lib.concatMap (l: languages.${l}) (
        choose "languages" (lib.attrNames languages)
      );
    }
    {
      plugin = "treesitter";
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
      plugin = "autopairs";
      name = "autopairs";
      file = "autopairs";
      plugins = [ pkgs.vimPlugins.nvim-autopairs ];
    }
    {
      plugin = "gitsigns";
      name = "git-signs-config";
      file = "git-signs";
      plugins = [ pkgs.vimPlugins.gitsigns-nvim ];
    }
    {
      plugin = "rose-pine";
      name = "rose-pine-config";
      file = "rose-pine-config";
      plugins = [ pkgs.vimPlugins.rose-pine ];
    }
  ];

  selected = choose "plugins" (lib.catAttrs "plugin" allModules);
  modules = lib.filter (m: !(m ? plugin) || lib.elem m.plugin selected) allModules;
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
