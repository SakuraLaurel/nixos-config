# 需求

- 单用户；无需考虑旧会话，我自会重启
- 具体配置与写法：主流、现代、优雅、简洁。约定优于配置，显式优于隐式
  - 无论是否采用官方推荐写法，都先搜索、了解
  - 减少间接引用；代码稍长 > （定义新结构、再从该结构里取回来）
  - 快速失败
- 只作为declarative pacman，不用于隔离环境
  - 检查kde的配置，plasma-manager未显式声明的项向我确认
- 同软件尽量只留1份；尽可能追求latest lts
  - 优先级：优雅 > 只留1份 > latest lts
  - 若只留1份需要复杂补丁，甚至无可避免（electron, flatpak），允许多份
  - 拿不准的情况，向我确认
- 多吃性能优化的免费午餐
- 只在晦涩的、有坑的地方注释
- git提交前，顺手用formatter格式化
- 及时清理和修复混乱的、失效的、冗余的状态

## 基准

- 0768b9edc498cc1a322c2b47f25253f5d1d33073
- 优化配置时，除上述版本外，不要看其他git历史
- debug时，可随意查看git历史

## flake.nix

- 思考写法是否多余，包括但不限于
  - 将pnpm传入pkgs.callPackage
  - 考虑多用户的sharedModules
  - 导出nix build, nix fmt命令
  - ...
- 若触发home-manager文件覆盖，主动报错

## hosts/laurel/default.nix

- 将缓存清理与前代清除合并，只留2条命令。语句按主流方式来
  - 清理到只剩3代
  - 清理到只有最新代
  - 只保留手动清理

## hosts/laurel/home.nix

- 如前所述，plasma的非声明状态是否被完全清除
- Python是否有运行不了线性代数库的风险
- 能否全面切换到zsh

## modules/nixos/ddns-go.nix

- 真的有这么多需要配置的地方吗

## flatpak

- nixpkgs.legacyPackages. 是否能通过flatpak安装QQ和微信？

## bug

- 启动时未连接显示器；后连接显示器，壁纸变为默认
- 注销桌面后移动鼠标，Plasma Login Manager卡死，需Ctrl + C恢复【已知问题，上游有补丁，等待合入】
