export GPG_TTY=$(tty)
export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"
gpg-connect-agent updatestartuptty /bye >/dev/null
#export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent"

wsearch() { w3m "https://lite.duckduckgo.com/lite/?q=$(printf '%s' "$*" | sed 's/ /+/g')"; }

nrbld() {
  local repo="$HOME/nixos-config"
  local action=""
  local do_gc=0 do_flake_update=0 do_pull=0 do_push=0 iso=0
  local opt OPTIND=1
  local host
  host="$(hostname -s)"

  local usage='nrbld
-l [pull --rebase before]
-u [flake update]
-i [build installer iso]
-d [dry-run]
-t [test]
-s [switch]
-p [commit + push after]
-g [collect garbage afterwards]
-h [help]'

  while getopts ":hstdgulpi" opt; do
    case "$opt" in
      h)  echo "$usage"; return 0;;
      s)  action="switch";;
      t)  action="test";;
      d)  action="dry-run";;
      i)  iso=1;;
      g)  do_gc=1;;
      l)  do_pull=1;;
      p)  do_push=1;;
      u)  do_flake_update=1;;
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

  if [ "$iso" -eq 1 ]; then

    if [ -n "$action" ]; then
      echo "nrbld: -i is not allowed with -s/-t/-d" >&2
      return 1
    fi

    git -C "$repo" add -A || return 1

    (cd "$repo" && nixos-rebuild build-image --flake "${repo}#installer" --image-variant iso-installer) || return 1
    echo "nrbld: image in $repo/result" >&2

  elif [ -n "$action" ]; then

    if [ "$host" = "installer" ]; then
      echo "nrbld: for hostname='$host', '$action' is forbidden" >&2
      return 1
    fi

    git -C "$repo" add -A || return 1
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

