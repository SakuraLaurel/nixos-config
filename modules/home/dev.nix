{
  config,
  pkgs,
  ...
}:
let
  repoPath = "${config.home.homeDirectory}/nixos-config";
  nvimConfig = "${repoPath}/modules/home/nvim";
in
{
  home = {
    packages = with pkgs; [
      # 编译与调试
      gcc
      gnumake
      cmake
      ninja
      pkg-config
      gdb
      python3

      # Neovim 调用的外部工具
      tree-sitter
      clang-tools
      ruff
      ty
      lua-language-server
      vscode-json-languageserver
      biome
      tombi
      rumdl
      fzf
      fd
      ripgrep
      wl-clipboard

      dsh
      dsh-tui
    ];

    file.".npmrc".text = ''
      registry=https://registry.npmmirror.com/
    '';
  };

  # 直接链接工作树，回滚系统代时仍会读取当前的 Lua。
  xdg.configFile.nvim.source = config.lib.file.mkOutOfStoreSymlink nvimConfig;

  programs.git = {
    enable = true;
    package = null; # git 由系统提供。
    settings = {
      user = {
        name = "SakuraLaurel";
        email = "brynhild@pku.edu.cn";
      };
      init.defaultBranch = "main";
      core.editor = "nvim";
    };
  };

  programs.pnpm.enable = true;

  programs.uv = {
    enable = true;
    settings = {
      python-downloads = "never";
      python-preference = "only-system";
    };
  };
}
