# ubuntu-zsh-config 维护说明

极简 Ubuntu Zsh 配置与安装脚本（对齐当前 macOS 的无框架 Zsh 组合）。

- 初始上游：https://github.com/yihuai-gao/ubuntu-config
- 在线文档：https://xiaoshecode.github.io/xiaoshecode/repos/ubuntu-zsh-config/
- 更新日期：2026-11-28

## 环境与使用

- 面向 Ubuntu 环境使用；运行 `./install.sh` 会备份已有 `~/.zshrc` 并写入极简配置。

本地语法检查入口：

- `bash -n install.sh`
- `zsh -n zshrc`

## 目录职责

- `zshrc` — 极简 Zsh 配置模板（`zsh-completions`、`zsh-autosuggestions`、`fzf`、`zoxide`、`zsh-syntax-highlighting`）
- `install.sh` — Ubuntu 安装脚本（`apt` 优先 + `~/.local` 回退）
- `README.md` — 安装与使用说明

## 本次整理

- 移除 Oh My Zsh、Powerlevel10k、Nerd Fonts、Conda、旧 Docker 配置及冗余截图。
- 统一为 `zshrc` + `install.sh` 极简方案，与 macOS 端当前配置保持一致。

## 检查记录

- **脚本与配置语法检查**（passed）：`bash -n install.sh` 与 `zsh -n zshrc` 通过，并在隔离 `HOME` 中验证 `zshrc` 加载无报错。
- **Ubuntu 实机安装**（not_run）：当前在 macOS 上完成更新，未在真实 Ubuntu 机器执行 `apt-get` 安装。

## 验证边界与待办

- 待在目标 Ubuntu 机器上执行 `./install.sh` 验证实机安装流程。

## 后续维护约定

保持极简原则：不引入重型 Shell 框架或字体强依赖；后续改动同步执行 `bash -n install.sh` 与 `zsh -n zshrc`。
