{ ... }:
{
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
}
