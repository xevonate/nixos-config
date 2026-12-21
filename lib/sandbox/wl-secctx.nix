# Builds the wl-secctx helper (see wl-secctx.c). Import as:
#   wlSecctx = import ./wl-secctx.nix { inherit pkgs; };
{ pkgs }:
pkgs.runCommandCC "wl-secctx"
  {
    nativeBuildInputs = [
      pkgs.wayland-scanner
      pkgs.pkg-config
    ];
    buildInputs = [ pkgs.wayland ];
  }
  ''
    xml=${pkgs.wayland-protocols}/share/wayland-protocols/staging/security-context/security-context-v1.xml
    wayland-scanner client-header "$xml" security-context-v1-client-protocol.h
    wayland-scanner private-code  "$xml" security-context-v1-protocol.c

    mkdir -p "$out/bin"
    cc -O2 -Wall -Wextra -std=c11 \
      -o "$out/bin/wl-secctx" \
      ${./wl-secctx.c} security-context-v1-protocol.c \
      -I. $(pkg-config --cflags --libs wayland-client)
  ''
