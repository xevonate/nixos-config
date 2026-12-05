export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent"

nrbld() {
  local repo="$HOME/nixos-config"
  local action=""
  local do_gc=0 do_flake_update=0 do_pull=0 do_push=0
  local opt OPTIND=1
  local usage='nrbld
-s [switch]
-t [test]
-d [dry-run]
-l [pull --rebase before]
-p [commit + push after]
-g [collect garbage afterwards]
-u [flake update]
-h [help]'

  while getopts ":hstdgulp" opt; do
    case "$opt" in
      h)  echo "$usage"; return 0;;
      s)  action="switch";;
      t)  action="test";;
      d)  action="dry-run";;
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

  if [ -n "$action" ]; then
    git -C "$repo" add -A || return 1
    sudo nixos-rebuild "$action" --flake "${repo}#${HOSTNAME}" || return 1
  fi

  if [ "$do_push" -eq 1 ]; then
    git -C "$repo" add -A || return 1
    git -C "$repo" diff --cached --quiet \
      || git -C "$repo" commit -m "nrbld: ${HOSTNAME} $(date -Iseconds)" \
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

