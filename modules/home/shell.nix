{
  config,
  pkgs,
  ...
}:
let
  repoPath = "${config.home.homeDirectory}/nixos-config";
in
{
  programs.ghostty = {
    enable = true;
    settings = {
      theme = "Rose Pine Dawn";
      # 族名需与 Nerd Font 一致，否则会回退到 CJK 等宽字体。
      font-family = "JetBrainsMono Nerd Font";
    };
  };

  programs.zsh = {
    enable = true;
    # 补全由 NixOS 的 /etc/zshrc 初始化。
    enableCompletion = false;
    shellAliases = {
      rebuild = ''nixos-rebuild switch --flake "${repoPath}#laurel" --sudo'';
      update = ''nix flake update --flake "${repoPath}" && rebuild'';
    };

    history = {
      size = 10000;
      save = 100000;
      append = true;
    };

    # PyPI 的 manylinux wheel 会加载系统 libstdc++，NixOS 默认搜不到。
    sessionVariables.LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib ];

    # 沿用 NixOS 提示符的样式。
    initContent = ''
      PROMPT='%B%F{green}[%n@%m:%~]%(!.#.$)%f%b '
    '';
  };
}
