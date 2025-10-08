# MySSH - SSH 配置管理工具

MySSH 是一个强大的 SSH 配置管理工具，完全兼容原生 SSH 命令，同时提供了便捷的别名管理功能。

## 🚀 特性

- **完全兼容 SSH** - 支持所有 SSH 命令参数和功能
- **别名管理** - 通过简单别名快速连接常用服务器
- **跨平台支持** - 支持 macOS 和 Linux 系统
- **安全可靠** - 安全的配置文件管理，不存储密码信息
- **易于使用** - 直观的命令行界面和友好的错误提示

## 📦 安装

### 快速安装（推荐）

```bash
# 克隆或下载项目文件
git clone <repository-url>
cd myssh

# 使用统一管理脚本安装
./myssh_manager.sh install

# 或者选择系统级安装
./myssh_manager.sh install system
```

### 传统安装方式

```bash
# 用户级安装（无需sudo）
./install.sh user

# 系统级安装（需要sudo）
./install.sh system

# 或者交互式选择
./install.sh
```

### 手动安装

```bash
# 复制脚本到系统路径
sudo cp myssh /usr/local/bin/

# 添加执行权限
sudo chmod 755 /usr/local/bin/myssh

# 验证安装
myssh --test
```

## 🔧 使用方法

### 基本概念

MySSH 支持两种使用模式：

1. **配置管理模式** - 使用 myssh 特定命令管理 SSH 配置
2. **SSH 兼容模式** - 完全替代原生 SSH 命令

### 配置管理

#### 添加新配置

```bash
myssh --add
```

系统会提示您输入 SSH 连接信息：
```
添加新的 SSH 配置
请输入 SSH 连接命令 (例如: s514-2@162.105.183.233 -p 2621):
> s514-2@162.105.183.233 -p 2621

请为此配置输入一个别名 (例如: GPU):
> GPU
```

#### 查看所有配置

```bash
myssh --list
```

输出示例：
```
已保存的 SSH 配置:

别名            用户名          主机地址             端口     密钥文件               创建时间
----            ------          --------             ----     --------               --------
GPU             s514-2          162.105.183.233      2621     无                    2025-01-08 15:30:00
Server          root            192.168.1.100        22       ~/.ssh/server_key     2025-01-08 14:20:00
```

#### 使用别名连接

```bash
myssh GPU
```

#### 删除配置

```bash
myssh --remove GPU
```

### SSH 完全兼容

MySSH 可以作为 SSH 的完整替代品，支持所有 SSH 参数：

#### 基本连接

```bash
myssh user@hostname
myssh -p 2222 user@hostname
myssh -i ~/.ssh/key.pem user@hostname
```

#### 端口转发

```bash
# 本地端口转发
myssh -L 8080:localhost:80 user@hostname

# 远程端口转发
myssh -R 2222:localhost:22 user@hostname

# SOCKS 代理
myssh -D 1080 user@hostname
```

#### 执行远程命令

```bash
myssh user@hostname "ls -la"
myssh -t user@hostname "top"
```

#### 高级选项

```bash
# X11 转发
myssh -X user@hostname

# 压缩传输
myssh -C user@hostname

# 自定义选项
myssh -o "ForwardAgent=yes" user@hostname
myssh -o "StrictHostKeyChecking=no" -p 2222 user@hostname

# 多选项组合
myssh -i ~/.ssh/key.pem -p 2222 -L 8080:localhost:80 -o "ServerAliveInterval=60" user@hostname
```

## 🛠️ 命令参考

### MySSH 特定命令

| 命令 | 描述 |
|------|------|
| `myssh --add` | 添加新的 SSH 配置 |
| `myssh --list` | 列出所有保存的配置 |
| `myssh --remove <别名>` | 删除指定配置 |
| `myssh --help` | 显示帮助信息 |
| `myssh --version` | 显示版本信息 |
| `myssh --test` | 运行自检测试 |

### SSH 兼容命令

所有标准的 SSH 命令格式都完全支持：

```bash
myssh [SSH_OPTIONS] [USER@]HOSTNAME [COMMAND]
```

## 📁 配置文件

MySSH 使用双重配置存储机制：

### 自定义配置文件

- **macOS**: `~/Library/Application Support/myssh/config`
- **Linux**: `~/.config/myssh/config`
- **其他**: `~/.myssh/config`

格式：
```
别名|用户名|主机地址|端口|密钥文件|创建时间|最后使用时间
```

### SSH 配置文件

自动在 `~/.ssh/config` 中生成标准 SSH 配置：

```ssh
# myssh: GPU
Host GPU
    HostName 162.105.183.233
    User s514-2
    Port 2621
# End myssh: GPU
```

## 🔒 安全特性

- **文件权限控制** - 配置文件设置为安全权限 (600)
- **不存储密码** - 仅保存连接参数，不保存敏感信息
- **输入验证** - 严格的参数验证和清理
- **原子操作** - 安全的配置文件更新机制

## 🐛 故障排除

### 常见问题

#### 1. 权限错误

```bash
# 确保脚本有执行权限
chmod +x /usr/local/bin/myssh

# 检查配置文件权限
ls -la ~/.ssh/config
ls -la ~/Library/Application\ Support/myssh/config
```

#### 2. SSH 连接失败

```bash
# 测试 SSH 转发功能
myssh -G user@hostname

# 运行自检测试
myssh --test
```

#### 3. 配置文件问题

```bash
# 检查配置文件语法
ssh -F ~/.ssh/config -T hostname

# 重新初始化配置环境
rm -rf ~/Library/Application\ Support/myssh
myssh --test  # 自动重新创建
```

### 调试模式

使用详细模式进行调试：

```bash
# SSH 调试
myssh -v user@hostname

# 更详细的调试
myssh -vvv user@hostname
```

## 🔄 管理和维护

### 统一管理脚本（推荐）

```bash
# 查看安装状态
./myssh_manager.sh status

# 安装（用户级默认）
./myssh_manager.sh install

# 安装（系统级）
./myssh_manager.sh install system

# 卸载
./myssh_manager.sh uninstall

# 查看帮助
./myssh_manager.sh help
```

### 传统方式

#### 升级

```bash
# 重新运行安装脚本（会自动备份旧版本）
./install.sh

# 或者指定安装模式
./install.sh user    # 用户级安装
./install.sh system  # 系统级安装
```

#### 卸载

```bash
# 使用专门卸载脚本
./uninstall.sh

# 或使用统一管理脚本
./myssh_manager.sh uninstall
```

### 卸载说明

卸载脚本会：
- ✅ 自动删除所有myssh安装
- ✅ 清理SSH配置中的myssh配置块
- ✅ 删除用户配置文件和保存的别名
- ✅ 清理shell配置中的PATH设置
- ✅ 创建重要配置的备份文件
- ⚠️  保留SSH密钥文件和其他SSH配置

### 手动卸载（可选）

如果自动卸载脚本无法使用，可以手动卸载：

```bash
# 1. 删除主程序文件
rm -f ~/bin/myssh ~/.local/bin/myssh /usr/local/bin/myssh

# 2. 删除配置目录
rm -rf ~/Library/Application\ Support/myssh
rm -rf ~/.config/myssh
rm -rf ~/.myssh

# 3. 清理SSH配置（手动编辑 ~/.ssh/config）
# 删除 "# myssh:" 和 "# End myssh:" 之间的所有内容

# 4. 清理PATH设置（手动编辑shell配置文件）
# 删除包含 "MySSH PATH configuration" 的行
```

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

本项目采用 MIT 许可证。

## 🔗 相关链接

- [OpenSSH 官方文档](https://www.openssh.com/manual.html)
- [SSH 配置最佳实践](https://man.openbsd.org/ssh_config)

---

**享受更简单的 SSH 连接管理体验！** 🎉