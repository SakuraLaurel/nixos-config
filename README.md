# laurel 的 NixOS 桌面

i5-12400 台式机，Plasma 6。仓库放在 `~/nixos-config`，系统入口是 `.#laurel`。

## 日常命令

| 命令 | 用途 |
| --- | --- |
| `rebuild` | 按当前 `flake.lock` 重建并切换系统，可在任意目录执行 |
| `update` | 更新 `flake.lock`，随后重建并切换系统 |
| `nix fmt` | 在仓库根目录格式化 Nix 文件 |
| `proxy-on` / `proxy-off` | 切换 KDE 和当前 shell 的手动代理，新开的交互式 shell 跟随这个开关 |
| `mihomo-update` | 下载并校验订阅，随后重启 mihomo |
| `gc` | 删除系统 profile 的历史代（`gc 3` 保留最近 3 代），清理 store 并重写启动菜单 |
| `sudo fwupdmgr refresh && sudo fwupdmgr update` | 检查并安装设备固件更新 |

- 清理只在手动运行 `gc` 时进行，不启用 `nix.gc`；启动菜单默认列出所有系统代，`gc` 后只剩当前代。
- 新建脚本或模块后，先用 `git add` 将文件纳入版本控制，flake 才能在重建时读取它。

## 改哪里

- `hosts/laurel/` 管主机。引导、网络、数据盘和 Nix 自身的配置在 `default.nix`，账户在 `users.nix`，`home.nix` 只负责组合 Home Manager 模块。
- `overlays/default.nix` 定义自定义包与覆盖，经 `nixpkgs.overlays` 注入；系统和 Home Manager 共用同一份 `pkgs`，直接写 `pkgs.dsh`、`pkgs.dsh-tui`。
- `modules/nixos/desktop.nix` 管 Plasma、字体、输入法和 Brave；`flatpak.nix` 启用系统 Flatpak 并清理旧 remote；`ddns-go.nix` 管动态 DNS。
- `modules/home/` 按领域拆分：`xdg.nix` 管 XDG 目录和 MIME 关联，`dev.nix` 管工具链、Neovim、git、uv/pnpm，`plasma.nix` 管 Plasma 偏好，`shell.nix` 管 zsh 和 Ghostty。
- **代理**用 `modules/nixos/mihomo.nix` 启用 NixOS 的 mihomo 服务。KDE 和 zsh 共用的地址在 `modules/home/proxy-client.nix`，切换代理和手动更新订阅的命令在同目录的 `proxy-client.sh`。
- **Flatpak** 的系统支持在 `modules/nixos/flatpak.nix`，应用在 `modules/home/flatpak.nix`，使用用户级安装和官方 flathub 远程；QQ、微信的更新由每周的 systemd timer 完成。
- **Neovim** 直接读取 `modules/home/nvim/`。改 Lua 后重开编辑器即可，回滚系统代仍会读取当前工作树。用 `:lua vim.pack.update()` 查看插件更新，确认后提交 `nvim-pack-lock.json`。
- **dsh** 使用 Numtide 的 `llm-agents.nix`，与 JSON 语言服务器、dsh-tui 一起在 `overlays/default.nix` 里覆盖，共用 nixpkgs 的 `nodejs_26`。npm 随 Node 提供，pnpm 来自同一份 nixpkgs。版本由 `flake.lock` 锁定。

## 代理与 DDNS

**代理。** 在 `~/.config/mihomo/subscription-url` 写入一行 HTTPS 订阅地址，设为 `0600`，运行 `mihomo-update`。服务读取 `~/.config/mihomo/subscription.yaml`。手动更新会先校验下载，再替换配置并重启。用 `systemctl status mihomo` 查看运行状态。

客户端默认使用 `127.0.0.1:7890`。订阅要提供 `mixed-port: 7890` 才能同时支持 HTTP 和 SOCKS。端口变更时同步修改 `proxy-client.nix` 的 `address`。已打开的其他 shell 需要各自切换。

**DDNS。** 管理页面在 `http://127.0.0.1:9876`。远程使用 `ssh -L 9876:127.0.0.1:9876 sakura@laurel` 转发后，在本机打开同一地址。配置和凭据保存在 `/var/lib/ddns-go/config.yaml`。

阿里云使用单独的 RAM 用户和 DNS 权限。配置 AAAA 记录，TTL 设为 600。IPv6 取址选「通过命令获取」，跳过临时地址和已弃用地址。

```bash
dev=$(ip -6 route show default | awk '{print $5; exit}'); ip -6 addr show dev "$dev" scope global -temporary | awk '$1 == "inet6" && $0 !~ /deprecated/ {sub(/\/.*/, "", $2); print $2; exit}'
```

## 桌面与登录

- Plasma 会在激活时重置受管文件中的手动修改。面板、时钟、壁纸、配色和 Xwayland 缩放已声明，GUI 里的改动会在下次重建后重置；截图目录和屏幕排列仍由 GUI 保存。桌面壁纸用 `~/Pictures/bliss.jpeg`，`Meta+L` 锁屏使用 KDE 默认壁纸。
- 开机或注销后的登录界面使用 `bliss.jpg`。首次部署或换图时运行 `sudo install -Dm644 ~/Pictures/bliss.jpg /var/lib/plasmalogin/wallpapers/bliss.jpg`。
- 启动时没接显示器、之后才接上时，Plasma 可能把新屏幕的壁纸设成默认；运行 `plasma-apply-wallpaperimage ~/Pictures/bliss.jpeg` 重新应用。
- 默认 shell 是 zsh，配置在 `modules/home/shell.nix`；bash 只用于脚本。新建交互式 shell 会读取代理开关。
- `Ctrl+Alt+T` 打开 Ghostty。US 键盘用 `Alt+Shift+5` 截全屏、`Alt+Shift+3` 截活动窗口、`Alt+Shift+4` 截选区。
- Brave 硬解可在播放视频时用 `sudo intel_gpu_top` 看 Video 引擎，或在 `brave://media-internals` 看解码器。
- 默认浏览器和媒体文件的打开方式由 `xdg.mimeApps` 声明，写入只读的 `~/.config/mimeapps.list`。
- 运行 `dsh-tui` 或 `dst` 打开终端界面。`flake.lock` 的 `dsh-tui-src` 决定插件版本。Home Manager 提供命令，dsh 的插件管理器在首次使用及版本切换时更新 `~/.dsh/profiles/dsh-tui` 里的同一份插件。
- QQ 和微信由 `modules/home/flatpak.nix` 以用户级 Flatpak 安装，来源官方 flathub。首次登录后由 `flatpak-managed-install.service` 下载，之后每周自动更新；用 `flatpak list` 查看。输入法在 Flatpak 里失效时，用系统设置的「应用程序权限 → Flatpak 设置」给对应应用补环境变量。
- SSH 仅接受公钥。更换 `~/.ssh/authorized_keys` 时保留现有会话，用新会话验证。
- root 和 sakura 共用 `/etc/nixos/sakura-password-hash`。改密码用 `sudo sh -c 'umask 077; mkpasswd > /etc/nixos/sakura-password-hash'`，再执行 `rebuild`。

## 重装到现有磁盘

先用 `lsblk -f` 核对 UUID。系统盘和 EFI 分区见 `hosts/laurel/hardware-configuration.nix`，数据盘见 `hosts/laurel/default.nix` 的 `fileSystems`。以下步骤复用原有子卷。需要 Wi-Fi 时，在安装环境运行 `nmcli --ask device wifi connect 'SSID'`。

**挂载。** 将下面两个设备路径换成核对过的值，在安装环境执行。

```bash
root_dev=/dev/disk/by-uuid/系统盘UUID
esp_dev=/dev/disk/by-uuid/EFI分区UUID
sudo mount --mkdir -o subvol=@,compress=zstd:3,noatime "$root_dev" /mnt
sudo mount --mkdir -o subvol=@home,compress=zstd:3,noatime "$root_dev" /mnt/home
sudo mount --mkdir -o subvol=@nix,compress=zstd:3,noatime "$root_dev" /mnt/nix
sudo mount --mkdir -o subvol=@log,compress=zstd:3,noatime "$root_dev" /mnt/var/log
sudo mount --mkdir "$esp_dev" /mnt/boot
```

**准备账户。** 仓库应位于 `/mnt/home/sakura/nixos-config`。如果目标卷还没有密码哈希，执行以下命令。全新家目录还需要恢复 sakura 的 SSH 公钥。

```bash
sudo mkdir -p /mnt/etc/nixos
sudo sh -c 'umask 077; mkpasswd > /mnt/etc/nixos/sakura-password-hash'
```

**安装并验证。** 确认 EFI 分区已挂到 `/mnt/boot`，再运行安装命令。

```bash
sudo nixos-install --root /mnt --no-root-passwd --flake /mnt/home/sakura/nixos-config#laurel \
  --option substituters https://mirrors.ustc.edu.cn/nix-channels/store
sudo nixos-enter --root /mnt -c 'passwd -S root && passwd -S sakura'
```

两个账户的第二列都应为 `P`。首次登录后确认仓库可写，用 `findmnt -M ~/maia` 和 `findmnt -M ~/ganette` 核对数据盘。`maia` 是 2T 单盘，`ganette` 是两块 256G SSD 组成的 Btrfs 卷。两者都用了 `nofail`，挂载失败也能进入桌面。

## 依赖仓库外状态的配置

按“重装后要恢复文件、手工设置或首次生成，才能复现当前行为”分组，这份配置有 12 组软件配置。另有 2 组宿主状态，涉及磁盘布局和系统回滚。

| 软件配置 | 依赖的状态 |
|---|---|
| 1. 本地账户密码 | root 和 sakura 共用 /etc/nixos/sakura-password-hash |
| 2. SSH | 登录授权在 ~/.ssh/authorized_keys，保留服务器身份还需要 /etc/ssh/ssh_host_* 主机密钥 |
| 3. Wi-Fi | NetworkManager 保存连接、凭据和 DNS 选项。当前 Wi-Fi 的 IPv4、IPv6 都设置了忽略自动 DNS |
| 4. DDNS | ddns-go 从 /var/lib/ddns-go/config.yaml 读取服务商、凭据和 IPv6 取址设置 |
| 5. Mihomo 订阅 | 更新需要 ~/.config/mihomo/subscription-url，启动时由 systemd 读取 ~/.config/mihomo/subscription.yaml |
| 6. 代理开关 | KDE 把 ProxyType 写入 ~/.config/kioslaverc，新开的 zsh 读取它。检查时代理已开启 |
| 7. 壁纸 | Plasma 引用 ~/Pictures/bliss.jpeg，登录界面引用 /var/lib/plasmalogin/wallpapers/bliss.jpg |
| 8. Plasma 手动偏好 | 截图目录和屏幕排列由 GUI 保存，plasmashellrc 还被显式排除在重置范围外 |
| 9. 配置仓库的位置 | Neovim 直接链接 ~/nixos-config/modules/home/nvim，rebuild 和 update 也使用固定仓库路径 |
| 10. Neovim 插件和本地产物 | 仓库锁定了 13 个插件。插件检出、Tree-sitter 解析器和 CodeDiff 动态库在用户目录中生成 |
| 11. dsh TUI | 插件安装在 ~/.dsh/profiles/dsh-tui，重装后需要恢复该 profile 或重新安装插件 |
| 12. QQ / 微信 | 聊天记录和登录状态在 ~/.var/app/com.qq.QQ 与 ~/.var/app/com.tencent.WeChat |

另外两组是磁盘布局和 Nix 历史代。前者依赖系统盘、EFI、maia、ganette 的 UUID 及 Btrfs 子卷。后者由手动运行 `gc` 清理到当前一代。
