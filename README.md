# ubuntu-zsh-config

极简 Ubuntu Zsh 配置，与当前 macOS 本地配置保持一致：不依赖 Oh My Zsh、Powerlevel10k 或 Nerd Fonts，仅保留 5 个高频组件。

## 包含内容

1. `zsh-completions`：增强 Tab 补全
2. `zsh-autosuggestions`：历史命令灰色提示（按 `→` 采纳）
3. `fzf`：模糊搜索（`Ctrl+R` 搜历史，`Ctrl+T` 搜文件）
4. `zoxide`：智能目录跳转（`z`）
5. `zsh-syntax-highlighting`：命令行语法高亮

## 快速安装（Ubuntu）

```bash
git clone git@github.com:xiaoshecode/ubuntu-zsh-config.git
cd ubuntu-zsh-config
./install.sh
exec zsh
```

常用参数：

```bash
./install.sh --ssh      # 通过 SSH 克隆回退插件（适合仅配置了 GitHub SSH 的机器）
./install.sh --no-chsh  # 不自动修改默认登录 shell
```

## 文件结构

- `zshrc`：极简 Zsh 配置模板，安装时会备份原有 `~/.zshrc` 后写入
- `install.sh`：优先使用 `apt` 安装系统包，并在旧版 Ubuntu（例如无 `zoxide` 包）或无 `sudo` 环境下自动回退到 `~/.local`
- `MAINTENANCE.md`：维护记录与检查说明

## 兼容说明

- `fzf` 优先使用 `fzf --zsh`（新版 fzf），在 Ubuntu 自带的旧版 `fzf` 上自动回退到 `/usr/share/doc/fzf/examples/` 下的补全与快捷键脚本。
- 若原有 `~/.zshrc` 存在自定义内容，安装脚本会将其备份为 `~/.zshrc.bak.<timestamp>`。

## 维护与在线文档

本仓库最初 Fork 自 [yihuai-gao/ubuntu-config](https://github.com/yihuai-gao/ubuntu-config)，现已重构为无 Oh My Zsh 的极简版本。

- [在线维护文档](https://xiaoshecode.github.io/xiaoshecode/repos/ubuntu-zsh-config/)
- [仓库维护说明](MAINTENANCE.md)
