{
  services.flatpak = {
    enable = true;
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
    ];
    packages = [
      "com.qq.QQ"
      "com.tencent.WeChat"
    ];
    # 聊天应用要能直接读写下载和文档目录。
    overrides.settings = {
      "com.qq.QQ".Context.filesystems = [
        "xdg-download"
        "xdg-documents"
      ];
      "com.tencent.WeChat".Context.filesystems = [
        "xdg-download"
        "xdg-documents"
      ];
    };
    uninstallUnmanaged = true;
    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };
  };
}
