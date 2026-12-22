export GPG_TTY=$(tty)
export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"
gpg-connect-agent updatestartuptty /bye >/dev/null

wsearch() { w3m "https://lite.duckduckgo.com/lite/?q=$(printf '%s' "$*" | sed 's/ /+/g')"; }

# true when the host imports the ISO image module (isoOnly = true in flake.nix)
_nrbld_iso_only() {
  [ "$(nix eval --raw "${1}#nixosConfigurations.${2}.config.system.build" \
        --apply 'b: if b ? isoImage then "1" else "0"' 2>/dev/null)" = "1" ]
}

nrbld() {
  local repo="$HOME/nixos-config"
  local action=""
  local do_gc=0 do_flake_update=0 do_pull=0 do_push=0 iso=0
  local install_host=""
  local opt OPTIND=1
  local host
  host="$(hostname -s)"

  local usage='nrbld
-l [pull --rebase before]
-u [flake update]
-i [build installer iso]
-I <host> [install <host> on its disko disk from this system]
-d [dry-run]
-t [test]
-s [switch]
-p [commit + push after]
-g [collect garbage afterwards]
-h [help]'

  while getopts ":hstdgulpiI:" opt; do
    case "$opt" in
      h)  echo "$usage"; return 0;;
      s)  action="switch";;
      t)  action="test";;
      d)  action="dry-run";;
      i)  iso=1;;
      I)  install_host="$OPTARG";;
      g)  do_gc=1;;
      l)  do_pull=1;;
      p)  do_push=1;;
      u)  do_flake_update=1;;
      :)  echo "nrbld: -$OPTARG needs an argument" >&2; return 1;;
      \?) echo "$usage" >&2; return 1;;
    esac
  done

  if [ "$do_pull" -eq 1 ]; then
    git -C "$repo" pull --rebase --autostash \
      || { echo "nrbld: pull failed, resolve manually" >&2; return 1; }
  fi

  if [ "$do_flake_update" -eq 1 ]; then
    nix flake update --flake "$repo" || return 1
  fi

  if [ -n "$install_host" ]; then

    if [ -n "$action" ] || [ "$iso" -eq 1 ]; then
      echo "nrbld: -I is not allowed with -s/-t/-d/-i" >&2
      return 1
    fi

    if [ "$install_host" = "$host" ]; then
      echo "nrbld: '$install_host' is the running system" >&2
      return 1
    fi

    git -C "$repo" add -A || return 1

    if _nrbld_iso_only "$repo" "$install_host"; then
      echo "nrbld: '$install_host' is ISO-only, build its image instead" >&2
      return 1
    fi

    # disk path from the flake (lib/mkDisk.nix names the disk after the host)
    local dev
    dev="$(nix eval --raw "${repo}#nixosConfigurations.${install_host}.config.disko.devices.disk.${install_host}.device")" \
      || { echo "nrbld: '$install_host' has no disko disk in the flake" >&2; return 1; }

    if [ ! -b "$dev" ]; then
      echo "nrbld: $dev is not connected" >&2
      return 1
    fi

    # refuse a disk with anything mounted or used as swap (covers the running system's disk)
    if [ -n "$(lsblk -nro MOUNTPOINTS "$dev" | tr -d '[:space:]')" ]; then
      echo "nrbld: something on $dev is in use, unmount it first:" >&2
      lsblk -o NAME,SIZE,MODEL,FSTYPE,MOUNTPOINTS "$dev" >&2
      return 1
    fi

    echo "nrbld: ALL DATA on this disk will be erased:" >&2
    lsblk -o NAME,SIZE,MODEL,SERIAL,FSTYPE,LABEL "$dev" >&2
    local answer
    read -r -p "Type '$install_host' to install: " answer
    if [ "$answer" != "$install_host" ]; then
      echo "nrbld: aborted" >&2
      return 1
    fi

    # disko (version from flake.lock) partitions and mounts, nixos-install copies the system;
    # disko-install is not used: its xcp copy step fails with "Read-only file system"
    local flake="${repo}#${install_host}"
    local mnt="/mnt/nrbld-${install_host}"
    local disko=(sudo env DISKO_SKIP_SWAP=1 nix run --inputs-from "$repo" disko --)
    local rc=0

    # confirmation above replaces disko's own wipe check
    "${disko[@]}" --mode destroy,format,mount --yes-wipe-all-disks \
      --root-mountpoint "$mnt" --flake "$flake" || rc=1

    if [ "$rc" -eq 0 ]; then
      sudo nixos-install --root "$mnt" --flake "$flake" \
        --no-root-password --no-channel-copy || rc=1
    fi

    # always unmount and deactivate LVM, so the disk can be unplugged
    "${disko[@]}" --mode unmount --root-mountpoint "$mnt" --flake "$flake" \
      || echo "nrbld: unmount failed, check: lsblk $dev" >&2

    if [ "$rc" -ne 0 ]; then
      echo "nrbld: installing $install_host failed" >&2
      return 1
    fi
    echo "nrbld: $install_host installed on $dev" >&2

  elif [ "$iso" -eq 1 ]; then

    if [ -n "$action" ]; then
      echo "nrbld: -i is not allowed with -s/-t/-d" >&2
      return 1
    fi

    git -C "$repo" add -A || return 1

    (cd "$repo" && nixos-rebuild build-image --flake "${repo}#installer" --image-variant iso-installer) || return 1
    echo "nrbld: image in $repo/result" >&2

  elif [ -n "$action" ]; then

    git -C "$repo" add -A || return 1

    # installer and isoOnly hosts (e.g. live) exist only as images
    if [ "$host" = "installer" ] || _nrbld_iso_only "$repo" "$host"; then
      echo "nrbld: for hostname='$host', '$action' is forbidden (ISO-only host)" >&2
      return 1
    fi
    sudo nixos-rebuild "$action" --flake "${repo}#${host}" || return 1
  fi

  if [ "$do_push" -eq 1 ]; then
    git -C "$repo" add -A || return 1
    git -C "$repo" diff --cached --quiet \
      || git -C "$repo" commit -m "nrbld: ${host} $(date -Iseconds)" \
      || return 1
    git -C "$repo" pull --rebase \
      && git -C "$repo" push \
      || echo "nrbld: push failed" >&2
  fi

  if [ "$do_gc" -eq 1 ]; then
    sudo nix-collect-garbage -d
  fi
}


goto() {
  local target=$(fd "$@" | fzf)
  local dir

  if [[ -n $target ]]; then
    if [[ -d $target ]]; then
      dir="$target"
    else
      dir=$(dirname "$target")
    fi

    cd "$dir" || return 1
  fi
}

lss() {
  local level=-1
  local args=()

  while [[ $# -gt 0 ]]; do
    case "$1" in
      -[0-9]*) level="${1#-}"; shift;;
      *) args+=("$1"); shift;;
    esac
  done

  if [[ $level -eq -1 ]]; then
    eza "${args[@]}"
  elif [[ $level -eq 0 ]]; then
    eza -T "${args[@]}"
  else
    eza -TL "$level" "${args[@]}"
  fi
}

