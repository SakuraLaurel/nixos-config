{
  config,
  laurelPackages,
  pkgs,
  ...
}:

let
  repoPath = "${config.home.homeDirectory}/nixos-config";
  nvimConfig = "${repoPath}/modules/home/nvim";

  # sudo 的 setuid 权限在 /run/wrappers/bin 上。
  bootClean = pkgs.writeShellApplication {
    name = "boot-clean";
    text = ''
      /run/wrappers/bin/sudo ${pkgs.nix}/bin/nix-collect-garbage -d
      /run/wrappers/bin/sudo /nix/var/nix/profiles/system/bin/switch-to-configuration boot
    '';
  };
in
{
  imports = [ ../../modules/home/proxy-client.nix ];

  home = {
    stateVersion = "26.11";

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
      laurelPackages.vscode-json-languageserver
      biome
      tombi
      rumdl
      fzf
      fd
      ripgrep
      wl-clipboard

      laurelPackages.dsh
      laurelPackages.dsh-tui
      bootClean
    ];

    file.".npmrc".text = ''
      registry=https://registry.npmmirror.com/
    '';
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "brave-browser.desktop";
      "x-scheme-handler/about" = "brave-browser.desktop";
      "x-scheme-handler/http" = "brave-browser.desktop";
      "x-scheme-handler/https" = "brave-browser.desktop";
      "x-scheme-handler/unknown" = "brave-browser.desktop";
      "inode/directory" = "org.kde.dolphin.desktop";

      "audio/mpeg" = "org.kde.haruna.desktop";
      "audio/mp4" = "org.kde.haruna.desktop";
      "audio/flac" = "org.kde.haruna.desktop";
      "audio/ogg" = "org.kde.haruna.desktop";
      "audio/x-opus+ogg" = "org.kde.haruna.desktop";
      "audio/vnd.wave" = "org.kde.haruna.desktop";
      # 兼容仍使用旧 MIME 名的 MKV 文件。
      "video/matroska" = "org.kde.haruna.desktop";
      "video/x-matroska" = "org.kde.haruna.desktop";
      "video/mp4" = "org.kde.haruna.desktop";
      "video/webm" = "org.kde.haruna.desktop";
      "video/ogg" = "org.kde.haruna.desktop";
      "video/quicktime" = "org.kde.haruna.desktop";
      "video/x-msvideo" = "org.kde.haruna.desktop";
    };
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

  programs.plasma = {
    enable = true;

    overrideConfig = true;
    resetFilesExclude = [ "plasmashellrc" ]; # 保留 Plasma 迁移记录。

    workspace = {
      colorScheme = "BreezeLight";
      wallpaper = "${config.home.homeDirectory}/Pictures/bliss.jpeg";
    };
    # overrideConfig 会重置壁纸，每次登录都要重新应用。
    startup.desktopScript."wallpaper_picture".runAlways = true;

    panels = [
      {
        height = 46;
        floating = true;
        widgets = [
          "org.kde.plasma.kickoff"
          "org.kde.plasma.pager"
          {
            iconTasks.launchers = [
              "preferred://filemanager"
              "preferred://browser"
            ];
          }
          "org.kde.plasma.marginsseparator"
          "org.kde.plasma.systemtray"
          {
            digitalClock.time.showSeconds = "always";
          }
          "org.kde.plasma.showdesktop"
        ];
      }
    ];

    fonts = {
      general = {
        family = "Noto Sans";
        pointSize = 10;
      };
      fixedWidth = {
        family = "JetBrainsMono Nerd Font";
        pointSize = 10;
      };
    };

    input.keyboard.numlockOnStartup = "on";
    spectacle.shortcuts = {
      captureEntireDesktop = "Alt+%";
      captureActiveWindow = "Alt+#";
      captureRectangularRegion = "Alt+$";
    };

    hotkeys.commands.ghostty = {
      name = "Ghostty";
      key = "Ctrl+Alt+T";
      command = "ghostty";
    };

    powerdevil.AC = {
      autoSuspend.action = "nothing";
      turnOffDisplay.idleTimeout = "never";
      dimDisplay.enable = false;
      powerButtonAction = "shutDown";
      powerProfile = "performance";
    };

    kscreenlocker = {
      autoLock = false;
      lockOnResume = false;
      lockOnStartup = false;
    };

    configFile = {
      spectaclerc.General.autoSaveImage = true;

      "plasma-localerc" = {
        Formats.LANG = "zh_CN.UTF-8";
        Translations.LANGUAGE = "zh_CN";
      };

      "kdeglobals".General = {
        TerminalApplication = "ghostty";
        TerminalService = "com.mitchellh.ghostty.desktop";
      };

      "kwinrc" = {
        Wayland.InputMethod = "/run/current-system/sw/share/applications/fcitx5-wayland-launcher.desktop";
        # KWin 用 ElectricBorder 枚举值记录概览的触发边缘。
        "Effect-overview".BorderActivate = 9;
        Xwayland.Scale = 1.3;
      };
    };
  };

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
