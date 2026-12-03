{ lib, pkgs, ... }:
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
      WorkingDirectory = "/var/lib/ddns-go";
      UMask = "0077";

      Restart = "on-failure";
      RestartSec = "10s";

      NoNewPrivileges = true;
      PrivateTmp = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      LockPersonality = true;
      CapabilityBoundingSet = "";
      # 枚举网卡和运行 ip 都需要 AF_NETLINK。
      RestrictAddressFamilies = [
        "AF_INET"
        "AF_INET6"
        "AF_UNIX"
        "AF_NETLINK"
      ];
    };
  };
}
