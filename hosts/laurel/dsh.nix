{
  base,
  lib,
  nodejs,
  pnpm,
  bubblewrap,
}:

let
  runtimePath = lib.makeBinPath [
    nodejs
    pnpm
    bubblewrap
  ];
in
base.overrideAttrs (old: {
  # 用户安装 profile 插件时也使用同一套工具链。
  postFixup = (old.postFixup or "") + ''
    wrapProgram "$out/bin/dsh" --prefix PATH : ${runtimePath}
  '';
  postInstallCheck = (old.postInstallCheck or "") + ''
    foreign=$(find "$out" -regextype posix-extended \( \
      -path '*/node_modules/@openai/codex' \
      -o -path '*/node_modules/@openai/codex-linux-*' \
      -o -path '*/node_modules/@anthropic-ai/claude-code*' \
      -o -path '*/node_modules/opencode-ai' \
      -o -path '*/node_modules/@google/gemini-cli' \
      -o -path '*/node_modules/@github/copilot' \
      -o -path '*/node_modules/@*/pi-coding-agent' \
      -o -regex '.*/(\.bin|bin)/(codex|claude|opencode|gemini|copilot|pi)' \
    \) -print -quit)
    if [[ -n "$foreign" ]]; then
      echo "dsh 包含额外的代理 CLI: $foreign" >&2
      exit 1
    fi

    # 普通 Web 页面在 Inspector worker 崩溃时仍会返回 200。
    (
      modules="$out/lib/node_modules/@deepseek-ai/dsh/node_modules"
      export HOME="$(mktemp -d)"
      "$out/bin/dsh" web --patch "$modules/@deepseek-ai/dsh-experimental-inspector-profile/cordis.patch.yml" \
        --no-open --port 0 > "$HOME/web.log" 2>&1 &
      pid=$!
      trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true' EXIT
      for _ in {1..80}; do
        grep -q 'dsh inspector:' "$HOME/web.log" && exit 0
        kill -0 "$pid" 2>/dev/null || break
        sleep 0.25
      done
      grep -iE 'error|unsupported|failed' "$HOME/web.log" >&2 || true
      exit 1
    )
  '';
})
