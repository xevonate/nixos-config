{ pkgs, lib }:
{
  name,
  pkg,
  bin ? name,
  args ? [ ], # fixed application arguments
  tools ? [ ], # extra programs on PATH inside the sandbox
  gui ? false, # Wayland + GPU
  audio ? false, # PulseAudio socket (playback and microphone)
  net ? false,
  tui ? false, # terminal app: keeps the controlling tty, passes TERM
  rwDirs ? [ ], # relative to $HOME, created at start
  roDirs ? [ ], # relative to $HOME, read-only, skipped when missing
}:
let
  path = lib.makeBinPath (
    [
      pkg
      pkgs.coreutils
    ]
    ++ tools
  );
  certs = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
  dataDirs = lib.makeSearchPath "share" [
    pkgs.shared-mime-info
    pkgs.adwaita-icon-theme
  ];
in
pkgs.writeShellScriptBin name ''
  set -eu
  runtime="''${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR not set}"

  args=(
    --die-with-parent --unshare-all --cap-drop ALL
    --proc /proc --dev /dev --tmpfs /tmp
    --ro-bind /nix/store /nix/store
    --symlink ${pkgs.bash}/bin/sh /bin/sh
    --ro-bind-try /etc/passwd /etc/passwd
    --ro-bind-try /etc/group /etc/group
    --ro-bind-try /etc/nsswitch.conf /etc/nsswitch.conf
    --ro-bind-try /etc/localtime /etc/localtime
    --clearenv
    --setenv HOME "$HOME"
    --setenv PATH ${path}
    --setenv LANG "''${LANG:-C.UTF-8}"
    --setenv LOCALE_ARCHIVE ${pkgs.glibcLocales}/lib/locale/locale-archive
    --tmpfs "$HOME" --chdir "$HOME"
    --tmpfs "$runtime" --setenv XDG_RUNTIME_DIR "$runtime"
  )

  # a second launch reaches the running instance through this directory
  mkdir -p -m 700 "$runtime/${name}"
  args+=(--bind "$runtime/${name}" "$runtime/${name}")

  ${lib.optionalString (!tui) ''
    # detach from the terminal (blocks TIOCSTI injection)
    args+=(--new-session)
  ''}
  ${lib.optionalString tui ''
    args+=(--setenv TERM "$TERM" --setenv TERMINFO_DIRS ${pkgs.ncurses}/share/terminfo)
  ''}
  ${lib.optionalString gui ''
    wl="''${WAYLAND_DISPLAY:?WAYLAND_DISPLAY not set}"
    args+=(
      --ro-bind "$runtime/$wl" "$runtime/$wl"
      --setenv WAYLAND_DISPLAY "$wl"
      --setenv XDG_SESSION_TYPE wayland
      --setenv QT_QPA_PLATFORM wayland
      --ro-bind-try /etc/fonts /etc/fonts # system fontconfig, same defaults as outside
      --setenv XDG_DATA_DIRS ${dataDirs}
      --setenv XCURSOR_PATH ${pkgs.adwaita-icon-theme}/share/icons
      --dev-bind-try /dev/dri /dev/dri
      --ro-bind-try /sys /sys
      --ro-bind-try /run/opengl-driver /run/opengl-driver
    )
  ''}
  ${lib.optionalString audio ''
    args+=(
      --ro-bind-try "$runtime/pulse/native" "$runtime/pulse/native"
      --setenv PULSE_SERVER "unix:$runtime/pulse/native"
    )
  ''}
  ${lib.optionalString net ''
    args+=(
      --share-net
      --ro-bind-try /etc/resolv.conf /etc/resolv.conf
      --ro-bind-try /etc/hosts /etc/hosts
      --setenv SSL_CERT_FILE ${certs}
    )
  ''}
  ${lib.concatMapStringsSep "\n" (d: ''
    mkdir -p "$HOME/${d}"
    args+=(--bind "$HOME/${d}" "$HOME/${d}")
  '') rwDirs}
  ${lib.concatMapStringsSep "\n" (d: ''args+=(--ro-bind-try "$HOME/${d}" "$HOME/${d}")'') roDirs}

  exec ${pkgs.bubblewrap}/bin/bwrap "''${args[@]}" ${pkg}/bin/${bin} ${lib.escapeShellArgs args} "$@"
''
