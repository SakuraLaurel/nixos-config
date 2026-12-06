{ pkgs, ... }:
{
  services.flatpak.enable = true;

  # 旧的系统级 flathub remote 没有 GPG key，应用已改用用户级安装；首次激活时清掉。
  system.activationScripts.flatpak-old-remote = {
    deps = [ "users" ];
    text = ''
      if ${pkgs.flatpak}/bin/flatpak --system remotes --columns=url 2>/dev/null |
        ${pkgs.gnugrep}/bin/grep -qx 'https://mirrors.ustc.edu.cn/flathub'; then
        ${pkgs.flatpak}/bin/flatpak --system remote-delete --force flathub || true
      fi
    '';
  };
}
