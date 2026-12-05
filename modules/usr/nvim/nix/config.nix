{ ... }: {
    name = "config";
    lua = builtins.readFile ../lua/config.lua;
}
