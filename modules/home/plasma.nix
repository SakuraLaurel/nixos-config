{
  config,
  ...
}:
{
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
}
