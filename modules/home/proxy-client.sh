# shellcheck shell=bash
_sakura_proxy() {
  local address=$1 bypass=$2 mode
  local -a key=(--file kioslaverc --group 'Proxy Settings' --key ProxyType)

  # 新开的 shell 读 KDE 当前的模式。手动切换时先写 KDE，再改当前 shell。
  if (( $# == 3 )); then
    mode=$3
    kwriteconfig6 "${key[@]}" --notify "$mode" || return
  else
    mode=$(kreadconfig6 "${key[@]}" --default 0) || return
  fi

  case $mode in
    1)
      export http_proxy="http://$address" https_proxy="http://$address"
      export no_proxy="$bypass"
      export HTTP_PROXY="$http_proxy" HTTPS_PROXY="$https_proxy"
      export NO_PROXY="$no_proxy"
      ;;
    0)
      unset http_proxy https_proxy no_proxy
      unset HTTP_PROXY HTTPS_PROXY NO_PROXY
      ;;
  esac
}

mihomo-update() (
  cd "$HOME/.config/mihomo" || exit
  local tmp
  tmp=$(mktemp "$PWD/.subscription.XXXXXX") || exit
  trap 'rm -f "$tmp"' EXIT
  curl -qfsSL --noproxy '*' --proto '=https' --proto-redir '=https' -A mihomo \
    --variable url@subscription-url --expand-url '{{url:trim}}' -o "$tmp" &&
    mihomo -t -d "$PWD" -f "$tmp" &&
    mv -fT "$tmp" subscription.yaml &&
    sudo systemctl restart mihomo
)
