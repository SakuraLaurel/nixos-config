{
  lib,
  pkgs,
  ...
}:
{
  systemd.services.ddns-go = {
    description = "ddns-go dynamic DNS client";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];

    # 网页里的 IPv6 取址命令在这个 PATH 下执行。
    path = with pkgs; [
      bash
      gawk
      iproute2
    ];

    serviceConfig = {
      ExecStart = "${lib.getExe pkgs.ddns-go} -l 127.0.0.1:9876 -c /var/lib/ddns-go/config.yaml";
      DynamicUser = true;
      StateDirectory = "ddns-go";
      StateDirectoryMode = "0700";
      UMask = "0077";
      Restart = "on-failure";
      RestartSec = "10s";
    };
  };
}
