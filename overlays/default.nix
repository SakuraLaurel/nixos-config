{ inputs }:
final: prev:
let
  system = final.stdenv.hostPlatform.system;
  # dsh 及其语言服务器固定用同一个 Node.js；不覆盖全局 nodejs，避免无关包重建。
  nodejs = final.nodejs_26;
  nodeArgs = {
    inherit nodejs;
    buildNpmPackage = final.buildNpmPackage.override { inherit nodejs; };
  };
in
{
  # 沙箱按名查找 bwrap；与 nixpkgs 的 deepseek-harness 一样由包自身提供。
  dsh = (inputs.llm-agents.packages.${system}.dsh.override nodeArgs).overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      wrapProgram $out/bin/dsh --prefix PATH : ${final.lib.makeBinPath [ final.bubblewrap ]}
    '';
  });

  dsh-tui = final.callPackage ../pkgs/dsh-tui.nix {
    inherit nodejs;
    inherit (final) dsh;
    src = inputs.dsh-tui-src;
  };

  vscode-json-languageserver = prev.vscode-json-languageserver.override nodeArgs;
}
