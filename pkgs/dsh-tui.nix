{
  pkgs,
  dsh,
  nodejs,
  pnpm,
  src,
}:
let
  inherit (pkgs.lib.importJSON "${src}/package.json") name version;
  launcher = pkgs.writeShellApplication {
    name = "dsh-tui";
    runtimeInputs = [
      dsh
      nodejs
      pnpm
      pkgs.bubblewrap
    ];
    text = ''
      if [[ "''${1:-}" == cli && "''${2:-}" == dsh ]]; then shift; fi
      if [[ "''${1:-}" == dsh ]]; then shift; exec dsh "$@"; fi

      pkg="''${DSH_HOME:-$HOME/.dsh}/profiles/dsh-tui/node_modules/${name}"
      if [[ $(cd "$pkg" 2>/dev/null && node -p 'require("./package.json").version') != ${version} ]]; then
        dsh plugin --profile dsh-tui add -w --save-exact '${name}@${version}'
      fi
      export DSH_TUI_HOST_ENTRY="''${DSH_TUI_HOST_ENTRY:-0}"
      exec node "$pkg/bin/dsh-tui.js" "$@"
    '';
  };
in
pkgs.symlinkJoin {
  pname = "dsh-tui";
  inherit version;
  paths = [ launcher ];
  postBuild = ''ln -s dsh-tui "$out/bin/dst"'';
  meta.mainProgram = "dsh-tui";
}
