# dotfiles

Arch Linux + Wayland 桌面配置。窗口管理器 niri，终端 alacritty，编辑器 neovim。

## 包含内容

| 目录 | 说明 |
|---|---|
| `nvim/` | Neovim 配置（lazy.nvim + blink.cmp + clangd + nvim-dap） |
| `niri/` | niri 窗口管理器（KDL 配置） |
| `alacritty/` | 终端模拟器 |
| `waybar/` | 状态栏（niri workspace 模块） |
| `mako/` | 通知守护 |
| `fish/`, `zsh/`, `starship.toml` | Shell 与提示符 |
| `fcitx5/`, `vinput/` | 中文输入法 |
| `gtk-3.0/`, `gtk-4.0/`, `qt5ct/`, `qt6ct/`, `environment.d/` | 主题与 Wayland 环境变量 |
| `btop/`, `glow/`, `superfile/`, `mpv/`, `kitty/` | 各类 TUI / 小工具 |
| `pacman/makepkg.conf` | 编译参数 |
| `mimeapps.list`, `menus/` | 默认应用关联 |

## 安装

```bash
git clone https://github.com/<你的用户名>/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` 会用 **symlink** 把仓库里的配置链到 `~/.config/`，已存在的文件先备份为 `*.pre-dotfiles`。

单独安装某一项：

```bash
./install.sh nvim alacritty niri
```

## 依赖

核心（必需）：

```bash
sudo pacman -S neovim niri alacritty waybar mako fish starship fcitx5
```

Neovim 侧（首次启动会自动下载插件）：

```bash
sudo pacman -S clang clang-tools gcc cmake ninja ccache ripgrep fd fzf tree-sitter-cli
```

`clangd` 取自系统 `/usr/bin/clangd`，不走 mason；`nvim-dap` 的 codelldb 由 mason 安装。

## Neovim 主要键位

`<leader>` = 空格。

| 键位 | 功能 |
|---|---|
| `<leader>ff` / `fg` | 找文件 / 全项目搜索 |
| `<leader>bb` / `br` / `bd` | CMake 构建 / 运行 / 调试 |
| `<leader>db` / `dc` / `dn` / `di` / `do` | 断点 / 继续 / 单步 |
| `<leader>cv` | 源文件 ↔ 头文件互跳 |
| `<leader>sr` | 全项目搜索替换（grug-far） |
| `<leader>cf` | 格式化当前 buffer |
| `<leader>o` | 符号大纲 |
| `<leader>e` | 文件树 |

完整列表：`:Telescope keymaps`。

## 注意

- 仓库不含任何凭证、订阅链接或浏览器 profile。
- `niri/config.kdl` 不含 `output` 节点，显示模式 / 缩放 / 位置全部走自动协商。需要固定时自行加：

  ```kdl
  output "eDP-1" {
      mode "1920x1080@120"
      scale 2
  }
  ```

  用 `niri msg outputs` 查输出名。
- `waybar/config` 中的 `on-click: "kitty -e htop"` 依赖 kitty，只用 alacritty 的话改成 `alacritty -e htop`。

## License

MIT
