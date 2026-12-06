{ pkgs, ... }:

let
  # 默认保留最近 3 代（含当前代）；`gc 1` 只保留当前代，`gc 0` 等非正整数直接报错。
  gc = pkgs.writeShellApplication {
    name = "gc";
    text = ''
      keep="''${1:-3}"
      if [[ ! $keep =~ ^[1-9][0-9]*$ ]]; then
        echo "usage: gc [generations>=1]" >&2
        exit 2
      fi
      if [[ $EUID -ne 0 ]]; then exec /run/wrappers/bin/sudo -- "$0" "$keep"; fi
      ${pkgs.nix}/bin/nix-env -p /nix/var/nix/profiles/system --delete-generations "+$keep"
      ${pkgs.nix}/bin/nix-collect-garbage
      /nix/var/nix/profiles/system/bin/switch-to-configuration boot
    '';
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ./users.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/ddns-go.nix
    ../../modules/nixos/flatpak.nix
    ../../modules/nixos/mihomo.nix
  ];

  # 不启用 nix.gc：清理只在手动运行 gc 时发生，随后重写启动菜单。
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = [
        "https://mirrors.ustc.edu.cn/nix-channels/store?priority=10"
        "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=20"
      ];
    };
    optimise.automatic = true;
  };

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot.enable = true;
    };
  };

  networking = {
    hostName = "laurel";
    networkmanager.enable = true;
  };

  # 数据盘。系统盘与 EFI 分区由 hardware-configuration.nix 生成。
  fileSystems = {
    # 2T 单盘。
    "/home/sakura/maia" = {
      device = "/dev/disk/by-uuid/56e5fcd6-897f-42d9-90a6-9d3bec6edc8a";
      fsType = "btrfs";
      options = [
        "compress=zstd"
        "noatime"
        "nofail"
        "x-systemd.device-timeout=10s"
      ];
    };
    "/home/sakura/ganette" = {
      # 两块 256G SSD 组成一个 Btrfs 卷，共用一个 UUID。
      device = "/dev/disk/by-uuid/f38c6d5a-3652-48cd-a2a2-6f7a18615959";
      fsType = "btrfs";
      options = [
        "compress=zstd"
        "noatime"
        "nofail"
        "x-systemd.device-timeout=10s"
      ];
    };
  };

  # 启动不等网络就绪。依赖 network-online.target 的服务可能早于联网启动。
  systemd.services.NetworkManager-wait-online.enable = false;

  services = {
    btrfs.autoScrub.enable = true;
    fwupd.enable = true;
    openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
    };
    # Wi-Fi 连接勾选「忽略自动 DNS」，避免并行查询 DHCP 下发的 DNS。
    resolved = {
      enable = true;
      settings.Resolve = {
        DNS = [
          "223.5.5.5"
          "119.29.29.29"
        ];
        Domains = [ "~." ];
      };
    };
  };

  hardware = {
    # USB 无线网卡会先枚举成 U 盘，需 usb_modeswitch 切到网卡模式。
    usb-modeswitch.enable = true;
    graphics = {
      enable = true;
      extraPackages = with pkgs; [
        intel-media-driver # VA-API（iHD）
        vpl-gpu-rt # Intel Quick Sync / oneVPL
      ];
    };
  };

  programs.zsh = {
    enable = true;
    # 提示符由 Home Manager 的 .zshrc 设置。
    promptInit = "";
  };

  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "zh_CN.UTF-8";

  # SSH 会话也需要 xterm-ghostty 等 terminfo。
  environment.enableAllTerminfo = true;
  environment.systemPackages = with pkgs; [
    gc
    git
    neovim
    nodejs_26
    unzip
    usb-modeswitch
    htop
    libva-utils
    intel-gpu-tools
    vulkan-tools
  ];

  system.stateVersion = "26.11";
}
