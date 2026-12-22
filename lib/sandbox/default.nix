{ pkgs, lib }:
let
  wlSecctx = import ./wl-secctx.nix { inherit pkgs; };
in
{
  name,
  pkg,
  bin ? name,
  args ? [ ], # fixed application arguments
  tools ? [ ], # extra programs on PATH inside the sandbox
  gui ? false, # Wayland, behind a filtered security-context socket
  gpu ? gui, # DRM devices + host GL drivers (only with gui)
  audio ? false, # PulseAudio socket (playback and microphone)
  net ? false,
  tui ? false, # terminal app: keeps the controlling tty, passes TERM
  rwDirs ? [ ], # relative to $HOME, created at start
  roDirs ? [ ], # relative to $HOME, read-only, skipped when missing
  runtimeBinds ? [ ], # relative to $XDG_RUNTIME_DIR, read-only (sockets of other services)
  roPaths ? [ ], # absolute, read-only, skipped when missing (sockets of system services)
  env ? { }, # extra variables; values are expanded by the shell ($runtime, $HOME)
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

  # ---------------------------------------------------------------------------
  # Script fragments, one per feature. Each one only appends to the bash array
  # "args"; the final command is assembled at the end of the script.
  # ---------------------------------------------------------------------------

  base = ''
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
  '';

  terminal =
    if tui then
      ''
        args+=(--setenv TERM "$TERM" --setenv TERMINFO_DIRS ${pkgs.ncurses}/share/terminfo)
      ''
    else
      ''
        # detach from the terminal (blocks TIOCSTI injection)
        args+=(--new-session)
      '';

  wayland = ''
    : "''${WAYLAND_DISPLAY:?WAYLAND_DISPLAY not set}"

    # The app never sees the compositor's own socket. Instead wl-secctx opens a
    # listener tagged with a Wayland security context; sway then withholds the
    # privileged protocols (screencopy, virtual keyboard/pointer, data-control,
    # layer-shell, ...) from anything that connects through it.
    secsock="$runtime/${name}/wl"
    ${wlSecctx}/bin/wl-secctx "$secsock" "${name}" &
    secpid=$!
    cleanup() { kill "$secpid" 2>/dev/null || true; rm -f "$secsock"; }
    trap cleanup EXIT INT TERM

    for _ in $(seq 1 200); do
      [ -S "$secsock" ] && break
      kill -0 "$secpid" 2>/dev/null || { echo "${name}: wl-secctx exited" >&2; exit 1; }
      sleep 0.02
    done
    [ -S "$secsock" ] || { echo "${name}: security-context socket not ready" >&2; exit 1; }

    # Expose the filtered socket under a plain relative name. Qt resolves an
    # absolute WAYLAND_DISPLAY, but winit/wayland-rs (alacritty, used by the
    # file picker) does not and fails with NoCompositor.
    args+=(
      --ro-bind "$secsock" "$runtime/wayland-sandbox"
      --setenv WAYLAND_DISPLAY wayland-sandbox
      --setenv XDG_SESSION_TYPE wayland
      --setenv QT_QPA_PLATFORM wayland
      --ro-bind-try /etc/fonts /etc/fonts # system fontconfig, same defaults as outside
      --setenv XDG_DATA_DIRS ${dataDirs}
      --setenv XCURSOR_PATH ${pkgs.adwaita-icon-theme}/share/icons
      --ro-bind-try /sys /sys
    )
  '';

  # Without it the app renders on the CPU; the kernel DRM interface stays out of reach.
  graphics = ''
    args+=(
      --dev-bind-try /dev/dri /dev/dri
      --ro-bind-try /run/opengl-driver /run/opengl-driver
    )
  '';

  pulse = ''
    args+=(
      --ro-bind-try "$runtime/pulse/native" "$runtime/pulse/native"
      --setenv PULSE_SERVER "unix:$runtime/pulse/native"
    )
  '';

  network = ''
    args+=(
      --share-net
      --ro-bind-try /etc/resolv.conf /etc/resolv.conf
      --ro-bind-try /etc/hosts /etc/hosts
      --setenv SSL_CERT_FILE ${certs}
    )
  '';

  homeRw = lib.concatMapStrings (d: ''
    mkdir -p "$HOME/${d}"
    args+=(--bind "$HOME/${d}" "$HOME/${d}")
  '') rwDirs;

  homeRo = lib.concatMapStrings (d: ''
    args+=(--ro-bind-try "$HOME/${d}" "$HOME/${d}")
  '') roDirs;

  runtimeRo = lib.concatMapStrings (d: ''
    args+=(--ro-bind-try "$runtime/${d}" "$runtime/${d}")
  '') runtimeBinds;

  pathsRo = lib.concatMapStrings (p: ''
    args+=(--ro-bind-try ${lib.escapeShellArg p} ${lib.escapeShellArg p})
  '') roPaths;

  extraEnv = lib.concatStrings (
    lib.mapAttrsToList (k: v: ''
      args+=(--setenv ${k} "${v}")
    '') env
  );

  launch =
    if gui then
      ''
        # Run in the foreground (not exec) so the EXIT trap fires and wl-secctx is
        # torn down when the app quits.
        rc=0
        "''${run[@]}" || rc=$?
        exit $rc
      ''
    else
      ''
        exec "''${run[@]}"
      '';
in
assert lib.assertMsg (gpu -> gui) "sandbox ${name}: gpu = true needs gui = true";
pkgs.writeShellScriptBin name ''
  set -eu
  runtime="''${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR not set}"

  ${base}
  ${terminal}
  ${lib.optionalString gui wayland}
  ${lib.optionalString gpu graphics}
  ${lib.optionalString audio pulse}
  ${lib.optionalString net network}
  ${homeRw}
  ${homeRo}
  ${runtimeRo}
  ${pathsRo}
  ${extraEnv}

  run=(${pkgs.bubblewrap}/bin/bwrap "''${args[@]}" ${pkg}/bin/${bin} ${lib.escapeShellArgs args} "$@")
  ${launch}
''
