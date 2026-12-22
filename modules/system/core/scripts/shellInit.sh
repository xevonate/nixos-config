export GPG_TTY=$(tty)
export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"
gpg-connect-agent updatestartuptty /bye >/dev/null

wsearch() { w3m "https://lite.duckduckgo.com/lite/?q=$(printf '%s' "$*" | sed 's/ /+/g')"; }

# true when the host imports the ISO image module (isoOnly = true in flake.nix)
_nrbld_iso_only() {
  [ "$(nix eval --raw "${1}#nixosConfigurations.${2}.config.system.build" \
        --apply 'b: if b ? isoImage then "1" else "0"' 2>/dev/null)" = "1" ]
}

# refuse a missing disk or one with anything mounted or used as swap
# (covers the running system's disk)
_nrbld_disk_free() {
  if [ ! -b "$1" ]; then
    echo "nrbld: $1 is not connected" >&2
    return 1
  fi

  if [ -n "$(lsblk -nro MOUNTPOINTS "$1" | tr -d '[:space:]')" ]; then
    echo "nrbld: something on $1 is in use, unmount it first:" >&2
    lsblk -o NAME,SIZE,MODEL,FSTYPE,MOUNTPOINTS "$1" >&2
    return 1
  fi
}

# _nrbld_confirm_erase <disk> <host>
_nrbld_confirm_erase() {
  local answer
  echo "nrbld: ALL DATA on this disk will be erased:" >&2
  lsblk -o NAME,SIZE,MODEL,SERIAL,FSTYPE,LABEL "$1" >&2
  read -r -p "Type '$2' to install: " answer
  if [ "$answer" != "$2" ]; then
    echo "nrbld: aborted" >&2
    return 1
  fi
}

# pick a connected whole USB disk, print its stable by-id path
_nrbld_pick_usb() {
  local link
  for link in /dev/disk/by-id/usb-*; do
    [ -b "$link" ] || continue
    [ "$(lsblk -dnro TYPE "$link")" = "disk" ] || continue
    # card readers show empty slots as 0-byte disks
    [ "$(lsblk -bdnro SIZE "$link")" -gt 0 ] || continue
    printf '%s\t%s\n' "$link" "$(lsblk -dnro SIZE "$link")"
  done | fzf --prompt="USB disk to erase> " | cut -f1
}

nrbld() {
  local repo="$HOME/nixos-config"
  local action=""
  local do_gc=0 do_flake_update=0 do_pull=0 do_push=0
  local install_host="" iso_host=""
  local opt OPTIND=1
  local host
  host="$(hostname -s)"

  local usage='nrbld
-l [pull --rebase before]
-u [flake update]
-i <host> [build iso of <host> (rainier, installer) and write it to a USB disk]
-I <host> [install <host> on its disko disk from this system]
-d [dry-run]
-t [test]
-s [switch]
-p [commit + push after]
-g [collect garbage afterwards]
-h [help]'

  while getopts ":hstdgulpi:I:" opt; do
    case "$opt" in
      h)  echo "$usage"; return 0;;
      s)  action="switch";;
      t)  action="test";;
      d)  action="dry-run";;
      i)  iso_host="$OPTARG";;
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

    if [ -n "$action" ] || [ -n "$iso_host" ]; then
      echo "nrbld: -I is not allowed with -s/-t/-d/-i" >&2
      return 1
    fi

    if [ "$install_host" = "$host" ]; then
      echo "nrbld: '$install_host' is the running system" >&2
      return 1
    fi

    git -C "$repo" add -A || return 1

    if _nrbld_iso_only "$repo" "$install_host"; then
      echo "nrbld: '$install_host' is ISO-only, use: nrbld -i $install_host" >&2
      return 1
    fi

    # disk path from the flake (lib/mkDisk.nix names the disk after the host)
    local dev
    dev="$(nix eval --raw "${repo}#nixosConfigurations.${install_host}.config.disko.devices.disk.${install_host}.device")" \
      || { echo "nrbld: '$install_host' has no disko disk in the flake" >&2; return 1; }

    _nrbld_disk_free "$dev" || return 1
    _nrbld_confirm_erase "$dev" "$install_host" || return 1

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

  elif [ -n "$iso_host" ]; then

    if [ -n "$action" ]; then
      echo "nrbld: -i is not allowed with -s/-t/-d" >&2
      return 1
    fi

    git -C "$repo" add -A || return 1

    local build="${repo}#nixosConfigurations.${iso_host}.config.system.build"
    local image
    if [ "$iso_host" = "installer" ]; then
      image="${build}.images.iso-installer"
    elif _nrbld_iso_only "$repo" "$iso_host"; then
      image="${build}.isoImage"
    else
      echo "nrbld: '$iso_host' is not an ISO host, use: nrbld -I $iso_host" >&2
      return 1
    fi

    # disk from the flake (isoDevice), otherwise picked from connected USB disks
    local dev
    dev="$(nix eval --raw "$build" --apply 'b: b.isoDevice or ""')" || return 1
    [ -n "$dev" ] || dev="$(_nrbld_pick_usb)"
    if [ -z "$dev" ]; then
      echo "nrbld: no USB disk selected" >&2
      return 1
    fi
    _nrbld_disk_free "$dev" || return 1

    nix build "$image" --out-link "$repo/result" || return 1
    local iso
    iso="$(find "$repo/result/iso/" -name '*.iso' -print -quit)"
    if [ -z "$iso" ]; then
      echo "nrbld: no .iso in $repo/result/iso" >&2
      return 1
    fi

    # the build takes a while: the disk may have been unplugged or mounted since
    _nrbld_disk_free "$dev" || return 1
    if [ "$(stat -Lc %s "$iso")" -gt "$(lsblk -bdnro SIZE "$dev")" ]; then
      echo "nrbld: $iso does not fit on $dev" >&2
      return 1
    fi
    _nrbld_confirm_erase "$dev" "$iso_host" || return 1

    # wipefs also removes the backup GPT at the end of the disk, which dd would leave;
    # conv=fsync: when dd returns, the disk can be unplugged
    if ! sudo wipefs -aq "$dev" \
      || ! sudo dd if="$iso" of="$dev" bs=4M conv=fsync status=progress; then
      echo "nrbld: writing $iso_host to $dev failed" >&2
      return 1
    fi
    echo "nrbld: $iso_host written to $dev, it can be unplugged" >&2

  elif [ -n "$action" ]; then

    git -C "$repo" add -A || return 1

    # installer and isoOnly hosts (e.g. rainier) exist only as images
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

