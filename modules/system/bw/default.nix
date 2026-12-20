{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.bitwarden-cli
    (pkgs.writeShellScriptBin "bwp-ask" (builtins.readFile ./bwp-ask.sh))
    (pkgs.writeShellScriptBin "bwp" (builtins.readFile ./bwp.sh))
  ];
}
