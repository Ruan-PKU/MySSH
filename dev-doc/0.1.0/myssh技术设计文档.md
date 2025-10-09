# MySSH 技术设计文档

## 目录
1. [概述](#概述)
2. [系统架构](#系统架构)
3. [功能设计](#功能设计)
4. [核心模块设计](#核心模块设计)
5. [数据结构设计](#数据结构设计)
6. [接口设计](#接口设计)
7. [错误处理机制](#错误处理机制)
8. [安全设计](#安全设计)
9. [实现细节](#实现细节)
10. [测试策略](#测试策略)
11. [部署和运维](#部署和运维)

## 概述

MySSH 是一个 SSH 配置管理工具，旨在提供简化的 SSH 连接管理同时保持与原生 SSH 客户端的完全兼容性。该工具支持别名快速连接，并可以作为 SSH 命令的完整替代品。

### 设计目标
- **完全兼容**: 支持所有 SSH 命令参数和功能
- **简化管理**: 通过别名简化常用连接的管理
- **跨平台**: 支持 macOS 和 Linux 系统
- **无侵入**: 不影响现有 SSH 配置和使用习惯

## 系统架构

### 整体架构图

```
┌─────────────────────────────────────────────────────────────┐
│                        MySSH 系统                           │
├─────────────────────────────────────────────────────────────┤
│  命令行接口 (CLI Interface)                                  │
│  ┌─────────────────┐  ┌─────────────────┐                  │
│  │   myssh 命令    │  │   参数解析器     │                  │
│  └─────────────────┘  └─────────────────┘                  │
├─────────────────────────────────────────────────────────────┤
│  核心控制层 (Control Layer)                                  │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────┐ │
│  │   命令路由器     │  │   配置管理器     │  │  SSH转发器   │ │
│  └─────────────────┘  └─────────────────┘  └─────────────┘ │
├─────────────────────────────────────────────────────────────┤
│  数据访问层 (Data Access Layer)                              │
│  ┌─────────────────┐  ┌─────────────────┐                  │
│  │  配置文件读写    │  │  SSH配置文件     │                  │
│  └─────────────────┘  └─────────────────┘                  │
├─────────────────────────────────────────────────────────────┤
│  系统接口层 (System Interface Layer)                         │
│  ┌─────────────────┐  ┌─────────────────┐                  │
│  │   文件系统       │  │   SSH 客户端     │                  │
│  └─────────────────┘  └─────────────────┘                  │
└─────────────────────────────────────────────────────────────┘
```

### 数据流架构

```
用户输入 → 命令解析 → 路由判断 → 功能执行 → SSH调用 → 系统响应
    ↓         ↓         ↓         ↓         ↓         ↓
  命令行    参数检查   myssh?   配置管理   原生SSH   返回结果
```

## 功能设计

### 1. 命令路由设计

```bash
main() {
    # 1. 参数验证
    # 2. 命令类型判断
    # 3. 路由到相应处理函数

    if is_myssh_command "$@"; then
        handle_myssh_command "$@"
    else
        forward_to_ssh "$@"
    fi
}
```

### 2. 功能模块划分

#### 2.1 配置管理模块
- **添加配置**: 解析 SSH 命令，提取连接参数
- **存储配置**: 双重存储机制（自定义格式 + SSH配置）
- **查询配置**: 别名查找和配置验证
- **删除配置**: 安全删除，包含确认机制

#### 2.2 命令转发模块
- **参数解析**: 完整保留用户输入的所有参数
- **别名检查**: 优先检查是否为保存的别名
- **SSH调用**: 无损转发到原生SSH客户端

#### 2.3 跨平台兼容模块
- **系统检测**: 自动识别操作系统类型
- **命令适配**: 处理不同系统的命令差异
- **路径处理**: 跨平台的配置文件路径管理

## 核心模块设计

### 1. 命令路由器 (Command Router)

```bash
# 核心路由逻辑
route_command() {
    local cmd="$1"

    case "$cmd" in
        --add|--list|--remove|--help|--version)
            return 0  # myssh 特定命令
            ;;
        *)
            return 1  # SSH 命令
            ;;
    esac
}

# 处理 myssh 特定命令
handle_myssh_command() {
    local cmd="$1"

    case "$cmd" in
        --add)     add_ssh_config ;;
        --list)    list_configs ;;
        --remove)  remove_config "$2" ;;
        --help)    show_help ;;
        --version) show_version ;;
    esac
}
```

### 2. 配置管理器 (Config Manager)

```bash
# 配置数据结构
# 格式: alias|user|host|port|identity_file|extra_options

# 添加配置
add_config() {
    local alias="$1"
    local user="$2"
    local host="$3"
    local port="$4"
    local identity_file="$5"

    # 1. 验证参数
    # 2. 检查别名冲突
    # 3. 保存到自定义配置文件
    # 4. 生成SSH配置并写入
    # 5. 设置文件权限
}

# 查询配置
get_config() {
    local alias="$1"
    grep "^$alias|" "$CONFIG_FILE" 2>/dev/null
}
```

### 3. SSH 转发器 (SSH Forwarder)

```bash
# 智能转发逻辑
forward_to_ssh() {
    local args=("$@")

    if should_use_alias "$@"; then
        # 使用保存的别名配置
        ssh "${args[@]}"
    else
        # 直接转发所有参数
        ssh "${args[@]}"
    fi
}

# 别名使用判断
should_use_alias() {
    [[ $# -gt 0 ]] && is_saved_alias "$1"
}
```

## 数据结构设计

### 1. 配置文件格式

#### 1.1 自定义配置文件 (~/.myssh_config)
```
# 格式: alias|user|host|port|identity_file|created_time|last_used
GPU|example-user|203.0.113.10|2621||2025-01-01|2025-01-15
Server|root|192.168.1.100|22|~/.ssh/server_key|2025-01-02|2025-01-14
```

#### 1.2 SSH 配置文件 (~/.ssh/config)
```
# myssh: GPU
Host GPU
    HostName 203.0.113.10
    User example-user
    Port 2621
    # IdentityFile ~/.ssh/id_rsa
# End myssh: GPU
```

### 2. 内存数据结构

```bash
# 配置记录结构
declare -A CONFIG_RECORD
CONFIG_RECORD=(
    ["alias"]="GPU"
    ["user"]="example-user"
    ["host"]="203.0.113.10"
    ["port"]="2621"
    ["identity_file"]=""
    ["created_time"]="2025-01-01"
    ["last_used"]="2025-01-15"
)
```

## 接口设计

### 1. 命令行接口

```bash
# myssh 特定命令
myssh --add                    # 添加新配置
myssh --list                   # 列出所有配置
myssh --remove <alias>         # 删除配置
myssh --help                   # 显示帮助
myssh --version                # 显示版本

# SSH 兼容命令
myssh [SSH_OPTIONS] [USER@]HOSTNAME [COMMAND]
```

### 2. 配置文件接口

```bash
# 读取配置
read_config() {
    local alias="$1"
    local line=$(grep "^$alias|" "$CONFIG_FILE")
    echo "$line" | cut -d'|' -f2-
}

# 写入配置
write_config() {
    local config_data="$1"
    echo "$config_data" >> "$CONFIG_FILE"
    chmod 600 "$CONFIG_FILE"
}

# 更新SSH配置
update_ssh_config() {
    local alias="$1"
    local ssh_config="$2"

    # 删除旧配置
    remove_ssh_config_block "$alias"

    # 添加新配置
    cat >> "$SSH_CONFIG_FILE" << EOF
$ssh_config
EOF
}
```

## 错误处理机制

### 1. 错误分类

```bash
# 错误码定义
E_SUCCESS=0           # 成功
E_INVALID_ARGS=1      # 无效参数
E_CONFIG_NOT_FOUND=2  # 配置不存在
E_PERMISSION_ERROR=3  # 权限错误
E_NETWORK_ERROR=4     # 网络错误
E_UNKNOWN_ERROR=99    # 未知错误
```

### 2. 错误处理函数

```bash
# 错误报告
error_exit() {
    local error_code="$1"
    local error_msg="$2"

    echo -e "${RED}错误: $error_msg${NC}" >&2
    exit "$error_code"
}

# 参数验证
validate_args() {
    local alias="$1"

    [[ -z "$alias" ]] && error_exit $E_INVALID_ARGS "别名不能为空"
    [[ "$alias" =~ [^a-zA-Z0-9_-] ]] && error_exit $E_INVALID_ARGS "别名包含非法字符"
}

# 权限检查
check_permissions() {
    local file="$1"

    [[ -f "$file" && ! -r "$file" ]] && error_exit $E_PERMISSION_ERROR "文件不可读: $file"
    [[ -d "$(dirname "$file")" && ! -w "$(dirname "$file")" ]] && error_exit $E_PERMISSION_ERROR "目录不可写: $(dirname "$file")"
}
```

## 安全设计

### 1. 文件权限控制

```bash
# 设置安全的文件权限
setup_secure_files() {
    # 配置文件权限
    chmod 700 "$CONFIG_DIR"
    chmod 600 "$CONFIG_FILE"
    chmod 600 "$SSH_CONFIG_FILE"

    # 确保属主正确
    chown $(id -u):$(id -g) "$CONFIG_FILE" "$SSH_CONFIG_FILE"
}
```

### 2. 输入验证

```bash
# 安全的输入验证
sanitize_input() {
    local input="$1"
    local type="$2"

    case "$type" in
        "alias")
            # 只允许字母、数字、下划线、连字符
            echo "$input" | grep -o '^[a-zA-Z0-9_-]\+$'
            ;;
        "hostname")
            # 基本主机名验证
            echo "$input" | grep -o '^[a-zA-Z0-9.-]\+$'
            ;;
        "port")
            # 端口号验证
            echo "$input" | grep -o '^[0-9]\+$' | head -1
            ;;
    esac
}
```

### 3. 路径安全

```bash
# 安全的路径处理
safe_path() {
    local path="$1"

    # 移除潜在的路径遍历攻击
    echo "$path" | sed 's/\.\.//g' | sed 's|^/||'
}
```

## 实现细节

### 1. 跨平台兼容实现

```bash
# 系统检测
detect_os() {
    case "$(uname -s)" in
        Darwin*) echo "macos" ;;
        Linux*)  echo "linux" ;;
        *)       echo "unknown" ;;
    esac
}

# 跨平台命令适配
safe_sed() {
    local os=$(detect_os)
    local pattern="$1"
    local file="$2"

    case "$os" in
        "macos")
            sed -i '' "$pattern" "$file"
            ;;
        "linux")
            sed -i "$pattern" "$file"
            ;;
    esac
}

# 跨平台路径处理
get_config_dir() {
    local os=$(detect_os)

    case "$os" in
        "macos")
            echo "$HOME/Library/Application Support/myssh"
            ;;
        "linux")
            echo "$HOME/.config/myssh"
            ;;
        *)
            echo "$HOME/.myssh"
            ;;
    esac
}
```

### 2. 配置文件操作实现

```bash
# 原子性配置更新
atomic_update_config() {
    local temp_file=$(mktemp)
    local config_file="$1"
    local new_content="$2"

    # 写入临时文件
    echo "$new_content" > "$temp_file"

    # 原子性移动
    mv "$temp_file" "$config_file"

    # 设置权限
    chmod 600 "$config_file"
}

# 配置备份
backup_config() {
    local config_file="$1"
    local backup_file="${config_file}.backup.$(date +%s)"

    cp "$config_file" "$backup_file"
    echo "$backup_file"
}
```

### 3. SSH 配置生成

```bash
# 生成SSH配置块
generate_ssh_config() {
    local alias="$1"
    local user="$2"
    local host="$3"
    local port="$4"
    local identity_file="$5"

    cat << EOF

# myssh: $alias
Host $alias
    HostName $host
    User $user
    Port $port
$(if [[ -n "$identity_file" ]]; then echo "    IdentityFile $identity_file"; fi)
# End myssh: $alias
EOF
}

# 清理SSH配置
cleanup_ssh_config() {
    local ssh_config="$SSH_CONFIG_FILE"
    local temp_file=$(mktemp)

    # 移除myssh配置块
    awk '
    /^# myssh:/ { in_block=1; next }
    /^# End myssh:/ { in_block=0; next }
    !in_block { print }
    ' "$ssh_config" > "$temp_file"

    mv "$temp_file" "$ssh_config"
}
```

## 测试策略

### 1. 单元测试

```bash
# 测试框架
run_test() {
    local test_name="$1"
    local test_function="$2"

    echo "运行测试: $test_name"
    if "$test_function"; then
        echo "✓ $test_name 通过"
    else
        echo "✗ $test_name 失败"
        return 1
    fi
}

# 测试用例示例
test_config_parsing() {
    local input="user@host -p 2222 -i key.pem"
    local expected="user|host|2222|key.pem"
    local result=$(parse_ssh_args $input)

    [[ "$result" == "$expected" ]]
}
```

### 2. 集成测试

```bash
# 端到端测试
test_full_workflow() {
    local test_alias="test_server_$$"

    # 添加配置
    echo "test@test.com -p 2222" | myssh --add "$test_alias"

    # 验证配置存在
    myssh --list | grep -q "$test_alias"

    # 测试连接（模拟）
    ssh -G "$test_alias" | grep -q "hostname test.com"

    # 清理
    myssh --remove "$test_alias" <<< "y"
}
```

### 3. 性能测试

```bash
# 性能基准测试
benchmark_performance() {
    local iterations=100
    local start_time=$(date +%s)

    for ((i=1; i<=iterations; i++)); do
        myssh --list > /dev/null
    done

    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    local avg_time=$(echo "scale=3; $duration / $iterations" | bc)

    echo "平均响应时间: ${avg_time}s"
}
```

## 部署和运维

### 1. 安装脚本

```bash
#!/bin/bash
# install.sh

# 安装路径
INSTALL_DIR="/usr/local/bin"
SCRIPT_NAME="myssh"

# 检查权限
check_install_requirements() {
    [[ $EUID -eq 0 ]] || { echo "需要root权限进行系统级安装"; exit 1; }
    command -v ssh >/dev/null 2>&1 || { echo "需要安装SSH客户端"; exit 1; }
}

# 执行安装
install_myssh() {
    # 复制脚本
    cp "$SCRIPT_NAME" "$INSTALL_DIR/"
    chmod 755 "$INSTALL_DIR/$SCRIPT_NAME"

    # 创建配置目录
    mkdir -p "$(dirname ~/.myssh_config)"
    touch ~/.myssh_config
    chmod 600 ~/.myssh_config

    echo "myssh 安装完成"
}

main() {
    check_install_requirements
    install_myssh
}

main "$@"
```

### 2. 配置迁移

```bash
# 从旧版本迁移配置
migrate_config() {
    local old_config="$HOME/.myssh_old"
    local new_config="$CONFIG_FILE"

    if [[ -f "$old_config" ]]; then
        # 转换旧格式到新格式
        convert_legacy_config "$old_config" "$new_config"

        # 备份旧配置
        mv "$old_config" "${old_config}.backup"

        echo "配置迁移完成"
    fi
}
```

### 3. 日志和监控

```bash
# 日志配置
setup_logging() {
    local log_dir="$HOME/.myssh/logs"
    mkdir -p "$log_dir"

    # 设置日志轮转
    cat > "$HOME/.myssh/logrotate.conf" << EOF
$log_dir/*.log {
    daily
    rotate 7
    compress
    missingok
    notifempty
}
EOF
}

# 操作日志
log_operation() {
    local operation="$1"
    local details="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    echo "[$timestamp] $operation: $details" >> "$HOME/.myssh/logs/operations.log"
}
```

## 总结

MySSH 技术设计采用模块化架构，确保了功能的完整性和系统的可维护性。通过智能的命令路由机制，实现了与原生SSH的完全兼容，同时提供了便捷的配置管理功能。跨平台设计和安全机制保证了工具在不同环境下的稳定运行。

该设计为后续的实现、测试和部署提供了清晰的技术指导，确保项目能够按照预期的质量和性能标准完成。