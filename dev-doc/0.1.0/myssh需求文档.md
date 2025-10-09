# MySSH - SSH 配置管理工具方案

## 项目概述

创建一个名为 `myssh` 的 SSH 配置管理工具，**完全兼容标准 SSH 命令**，允许用户通过简单的别名管理 SSH 连接，同时可以作为 SSH 的完整替代品使用。

## 核心功能

### 1. 添加 SSH 配置 (`myssh --add`)
- 解析完整的 SSH 命令，如 `example-user@192.168.1.100 -p 22`
- 提取用户名、主机地址、端口、密钥文件等信息
- 交互式询问用户为配置指定别名
- 支持覆盖已存在的配置

### 2. 快速连接 (`myssh <别名>`)
- 通过别名直接连接到对应服务器
- 验证别名是否存在
- 提供友好的错误提示

### 3. **完整 SSH 兼容** (`myssh [SSH_OPTIONS] [USER@]HOSTNAME [COMMAND]`)
- 支持所有标准 SSH 命令行参数
- 完全可以作为 `ssh` 命令的替代品使用
- 所有 SSH 功能都保持不变

### 4. 配置管理功能
- `myssh --list`: 列出所有保存的配置，以表格形式展示
- `myssh --remove <别名>`: 删除指定配置，需确认操作
- `myssh --help`: 显示帮助信息

## 技术实现方案

### 存储方案
1. **自定义配置文件**: `~/.myssh_config`
   - 格式: `别名|用户名|主机地址|端口|密钥文件`
   - 优点: 简单易读，便于程序解析

2. **SSH 配置文件**: `~/.ssh/config`
   - 在标准 SSH 配置中添加 Host 配置
   - 优点: 与原生 SSH 工具兼容，支持 `ssh <别名>` 命令
   - 格式:
   ```
   # myssh: GPU
   Host GPU
       HostName 203.0.113.10
       User example-user
       Port 2621
       IdentityFile ~/.ssh/id_rsa
   # End myssh: GPU
   ```

### 脚本结构
```bash
#!/bin/bash

# 配置文件路径定义
CONFIG_FILE="$HOME/.myssh_config"
SSH_CONFIG_FILE="$HOME/.ssh/config"

# 核心函数
- detect_os()             # 检测操作系统
- safe_sed()              # 跨平台 sed 命令
- parse_ssh_args()        # 解析 SSH 参数
- is_myssh_command()      # 判断是否为 myssh 特定命令
- forward_to_ssh()        # 转发到原生 SSH
- add_ssh_config()        # 添加配置
- connect_ssh()           # 连接服务器
- list_configs()          # 列出配置
- remove_config()         # 删除配置
- show_help()             # 显示帮助

# 主程序逻辑
main() {
    # 检查是否为 myssh 特定命令
    if is_myssh_command "$@"; then
        handle_myssh_command "$@"
    else
        # 转发到原生 SSH，但先检查是否为别名
        forward_to_ssh "$@"
    fi
}
```

### SSH 参数解析和转发机制
```bash
# 判断是否为 myssh 特定命令
is_myssh_command() {
    case "$1" in
        --add|--list|--remove|--help|--version)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

# 检查是否为保存的别名
is_saved_alias() {
    local alias_name="$1"
    grep -q "^$alias_name|" "$CONFIG_FILE" 2>/dev/null
}

# SSH 参数转发机制
forward_to_ssh() {
    local args=("$@")

    # 检查第一个参数是否为保存的别名
    if [[ $# -gt 0 ]] && is_saved_alias "$1"; then
        # 使用保存的配置连接
        echo -e "${GREEN}正在使用别名连接: $1${NC}"
        ssh "$@"
        return $?
    fi

    # 检查是否为标准 SSH 连接格式
    if [[ $# -gt 0 ]]; then
        # 直接转发所有参数给原生 SSH
        echo -e "${BLUE}转发到原生 SSH: ssh $*${NC}"
        ssh "$@"
        return $?
    fi

    # 没有参数时显示帮助
    show_help
}
```

### 完整的命令兼容性支持
```bash
# 支持的所有 SSH 命令格式示例：
# myssh user@hostname
# myssh -p 2222 user@hostname
# myssh -i ~/.ssh/key.pem user@hostname
# myssh -L 8080:localhost:80 user@hostname
# myssh -R 2222:localhost:22 user@hostname
# myssh -D 1080 user@hostname
# myssh user@hostname command
# myssh -t user@hostname command
# myssh -o "ForwardAgent=yes" user@hostname
# 以及所有其他 SSH 参数组合
```

### 命令行参数解析
- 使用 Bash 内置参数解析
- 支持格式: `username@hostname [-p port] [-i identity_file]`
- 正则表达式提取关键信息

### 错误处理和用户体验
- 彩色输出提示信息
- 详细的错误提示
- 操作确认机制
- 参数验证

## 安装和使用流程

### 安装步骤
1. 下载脚本到 `/usr/local/bin/myssh` 或 `~/bin/myssh`
2. 添加执行权限: `chmod +x myssh`
3. 确保 `~/bin` 在 PATH 中

### 使用示例
```bash
# ===== myssh 特定命令 =====
# 添加配置
myssh --add
# 输入: example-user@192.168.1.100 -p 22
# 输入别名: GPU

# 使用别名快速连接
myssh GPU

# 列出所有配置
myssh --list

# 删除配置
myssh --remove GPU

# 查看帮助
myssh --help

# ===== 完全兼容 SSH 命令 =====
# 基本 SSH 连接
myssh example-user@192.168.1.100

# 指定端口连接
myssh -p 2621 example-user@203.0.113.10

# 使用密钥文件
myssh -i ~/.ssh/mykey.pem user@hostname

# 端口转发
myssh -L 8080:localhost:80 user@hostname

# 反向端口转发
myssh -R 2222:localhost:22 user@hostname

# SOCKS 代理
myssh -D 1080 user@hostname

# 执行远程命令
myssh user@hostname "ls -la"

# 强制分配伪终端
myssh -t user@hostname "top"

# SSH 选项配置
myssh -o "ForwardAgent=yes" user@hostname
myssh -o "StrictHostKeyChecking=no" -p 2222 user@hostname

# X11 转发
myssh -X user@hostname

# 压缩传输
myssh -C user@hostname

# 多选项组合
myssh -i ~/.ssh/key.pem -p 2222 -L 8080:localhost:80 -o "ServerAliveInterval=60" user@hostname

# ===== 注意 =====
# 所有上述 SSH 命令都会被直接转发给原生 SSH 客户端
# 保持 100% 兼容性，支持所有 SSH 功能和参数
```

## 扩展功能建议

### 短期扩展
1. **配置导入导出**: 支持备份和恢复配置
2. **批量操作**: 支持批量添加/删除配置
3. **配置验证**: 测试连接是否可用

### 长期扩展
1. **GUI 界面**: 提供图形化配置界面
2. **配置同步**: 支持多设备配置同步
3. **连接历史**: 记录连接历史和常用配置
4. **标签分组**: 支持为配置添加标签和分组

## 跨平台兼容性设计

### 操作系统兼容性
- **macOS**: 支持 macOS 10.14+，使用 BSD 兼容的命令行工具
- **Linux**: 支持主流发行版（Ubuntu、CentOS、Debian、Fedora等）
- **Shell兼容**: 支持 bash、zsh、fish 等主流 shell

### 平台差异处理
```bash
# 检测操作系统
detect_os() {
    case "$(uname -s)" in
        Darwin*)    echo "macOS" ;;
        Linux*)     echo "Linux" ;;
        *)          echo "Unknown" ;;
    esac
}

# 平台特定的 sed 命令
safe_sed() {
    local os=$(detect_os)
    case "$os" in
        macOS)
            sed -i '' "$@"
            ;;
        Linux)
            sed -i "$@"
            ;;
    esac
}

# 跨平台的路径处理
get_config_path() {
    local config_dir="$HOME/.config/myssh"
    if [[ "$(detect_os)" == "macOS" ]]; then
        # macOS 可以使用 ~/Library/Application Support
        [[ -d "$HOME/Library/Application Support" ]] && \
            config_dir="$HOME/Library/Application Support/myssh"
    fi
    mkdir -p "$config_dir"
    echo "$config_dir/config"
}
```

### 依赖管理
- **基础依赖**: 仅依赖系统预装工具（bash、sed、grep、awk）
- **可选依赖**:
  - `netcat` 用于连接测试
  - `jq` 用于 JSON 格式配置（未来扩展）
- **SSH 客户端**: 使用系统自带的 OpenSSH 客户端

## 兼容性考虑

- 兼容 macOS 和 Linux 系统
- 与原生 SSH 客户端完全兼容
- 不影响现有 SSH 配置
- 支持所有标准 SSH 参数

## 安全考虑

- 配置文件权限控制 (600)
- 不存储密码信息
- 支持现有 SSH 密钥管理
- 敏感信息处理

## 实现优先级

1. **高优先级**: 基本的添加、连接、列表、删除功能
2. **中优先级**: 错误处理、用户体验优化
3. **低优先级**: 扩展功能和高级特性