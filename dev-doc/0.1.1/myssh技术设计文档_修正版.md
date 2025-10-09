# MySSH 0.1.1 技术设计文档 - myssh 程序自动更新功能

## 概述

MySSH 0.1.1 版本的核心目标是为 **myssh 主程序**添加**自动更新功能**。与传统的安装脚本更新不同，本版本专注于让 myssh 程序具备从 GitHub 仓库检查版本并自我更新的能力。

**架构原则**:
- **setup.sh**: 保持原有设计，仅负责安装当前目录的 myssh 程序，不涉及任何网络通信
- **myssh**: 新增完整的自动更新能力，包括版本检查、下载、安装和回滚功能

### 设计目标
- **自动化更新**: 提供全自动的版本检查和更新功能
- **安全可靠**: 确保更新过程的安全性和可靠性
- **用户友好**: 提供清晰的用户交互和状态反馈
- **向后兼容**: 保持与现有版本的完全兼容性
- **职责分离**: setup.sh 专注安装，myssh 专注更新

## 系统架构

### 整体架构图

```
┌─────────────────────────────────────────────────────────────────┐
│                    MySSH 0.1.1 更新系统架构                       │
├─────────────────────────────────────────────────────────────────┤
│  用户接口层 (User Interface Layer)                               │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │ setup.sh    │  │ myssh       │  │ 命令行参数   │             │
│  │ (仅安装)     │  │ (更新功能)   │  │ 解析器       │             │
│  └─────────────┘  └─────────────┘  └─────────────┘             │
├─────────────────────────────────────────────────────────────────┤
│  更新控制层 (Update Control Layer) - 仅在 myssh 中               │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │ 版本管理器   │  │ 更新调度器   │  │ 用户交互     │             │
│  └─────────────┘  └─────────────┘  └─────────────┘             │
├─────────────────────────────────────────────────────────────────┤
│  网络通信层 (Network Layer) - 仅在 myssh 中                     │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │ GitHub API  │  │ HTTP客户端   │  │ 网络状态检测 │             │
│  │ 客户端       │  │             │  │             │             │
│  └─────────────┘  └─────────────┘  └─────────────┘             │
├─────────────────────────────────────────────────────────────────┤
│  文件操作层 (File Operation Layer) - 仅在 myssh 中               │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │ 源码下载器   │  │ 备份管理器   │  │ 自我更新器   │             │
│  └─────────────┘  └─────────────┘  └─────────────┘             │
└─────────────────────────────────────────────────────────────────┘
```

### 更新流程架构

```
用户执行 myssh --update → 版本检查 → GitHub API查询 → 版本比较 → 用户确认
        ↓                     ↓           ↓           ↓           ↓
   命令解析            本地版本获取   远程版本获取   更新决策   交互确认
        ↓                     ↓           ↓           ↓           ↓
   下载源码 → 解压验证 → 备份当前 → 原子替换 → 功能验证 → 清理完成
        ↓         ↓         ↓         ↓         ↓         ↓
   GitHub下载  完整性检查  创建备份   自我更新   测试运行   状态更新
```

## myssh 更新模块设计

### 1. 更新主控制模块

#### 1.1 版本信息管理
```bash
# src/myssh 中的版本信息
readonly MYSSH_VERSION="0.1.1"
readonly GITHUB_REPO="Ruan-PKU/MySSH"
readonly GITHUB_API="https://api.github.com/repos/Ruan-PKU/MySSH/releases/latest"

# 缓存和日志文件
UPDATE_CACHE_FILE="$HOME/.myssh_update_cache"
UPDATE_LOG_FILE="$HOME/.myssh_update.log"
BACKUP_DIR="$HOME/.myssh_backups"

# 更新配置
UPDATE_CHECK_INTERVAL=7  # 天
MAX_BACKUPS=5
NETWORK_TIMEOUT=10  # 秒
```

#### 1.2 更新检查逻辑
```bash
check_for_updates() {
    local force_check="$1"

    # 检查缓存是否有效
    if should_use_cache; then
        local cached_version=$(read_version_cache)
        if [[ -n "$cached_version" ]]; then
            compare_with_cached "$cached_version"
            return $?
        fi
    fi

    # 网络连接检查
    if ! check_network_connectivity; then
        echo "网络连接不可用，无法检查更新"
        return $E_NETWORK_ERROR
    fi

    # 获取远程版本
    local remote_version=$(get_remote_version)
    if [[ -z "$remote_version" ]]; then
        echo "无法获取远程版本信息"
        return $E_NETWORK_ERROR
    fi

    # 更新缓存
    write_version_cache "$remote_version"

    # 版本比较
    if version_update_needed "$MYSSH_VERSION" "$remote_version"; then
        echo "发现新版本: $remote_version (当前: $MYSSH_VERSION)"
        return 1  # 需要更新
    else
        echo "当前已是最新版本: $MYSSH_VERSION"
        return 0  # 无需更新
    fi
}
```

## 版本管理系统

### 1. 版本号格式

#### 1.1 语义化版本号
```
格式: vMAJOR.MINOR.PATCH[-PRERELEASE][+BUILD]
示例: v0.1.1, v0.2.0-beta, v1.0.0+build123

比较规则:
- 优先比较 MAJOR 版本
- 其次比较 MINOR 版本
- 最后比较 PATCH 版本
- 预发布版本 < 正式版本
```

#### 1.2 版本比较算法
```bash
# 版本比较函数
version_compare() {
    local version1="$1"  # 当前版本
    local version2="$2"  # 远程版本

    # 移除 'v' 前缀
    local v1=${version1#v}
    local v2=${version2#v}

    # 分割版本号
    IFS='.' read -ra v1_parts <<< "$v1"
    IFS='.' read -ra v2_parts <<< "$v2"

    # 逐级比较
    for i in {0..2}; do
        local part1=${v1_parts[$i]:-0}
        local part2=${v2_parts[$i]:-0}

        if [[ $part1 -lt $part2 ]]; then
            return 0  # version1 < version2
        elif [[ $part1 -gt $part2 ]]; then
            return 1  # version1 > version2
        fi
    done

    return 2  # version1 == version2
}

# 检查是否需要更新
version_update_needed() {
    local current="$1"
    local latest="$2"

    version_compare "$current" "$latest"
    local result=$?

    # 返回 0 表示需要更新
    [[ $result -eq 0 ]]
}
```

### 2. 版本缓存机制

#### 2.1 缓存管理
```bash
# 读取版本缓存
read_version_cache() {
    local cache_file="$UPDATE_CACHE_FILE"
    local cache_timeout="${1:-604800}"  # 7天默认超时

    if [[ -f "$cache_file" ]]; then
        local cache_content=$(cat "$cache_file")
        local cache_time=$(echo "$cache_content" | cut -d'|' -f1)
        local current_time=$(date +%s)

        # 检查缓存是否过期
        if [[ $((current_time - cache_time)) -lt $cache_timeout ]]; then
            echo "$cache_content" | cut -d'|' -f2
            return 0
        fi
    fi

    return 1  # 缓存无效或过期
}

# 写入版本缓存
write_version_cache() {
    local version="$1"
    local current_time=$(date +%s)

    echo "$current_time|$version|github_api" > "$UPDATE_CACHE_FILE"
    chmod 600 "$UPDATE_CACHE_FILE"
}
```

## GitHub API 集成

### 1. API 客户端设计

#### 1.1 HTTP 请求函数
```bash
# HTTP 请求函数
http_request() {
    local url="$1"
    local timeout="${2:-10}"
    local user_agent="${3:-MySSH-Update/$MYSSH_VERSION}"

    # 优先使用 curl
    if command -v curl >/dev/null 2>&1; then
        curl_request "$url" "$timeout" "$user_agent"
    # 备选使用 wget
    elif command -v wget >/dev/null 2>&1; then
        wget_request "$url" "$timeout" "$user_agent"
    else
        error_exit "无法找到可用的 HTTP 客户端工具"
    fi
}

# curl 实现
curl_request() {
    local url="$1"
    local timeout="$2"
    local user_agent="$3"

    curl -s -m "$timeout" \
         -H "User-Agent: $user_agent" \
         -H "Accept: application/vnd.github.v3+json" \
         "$url"
}
```

#### 1.2 GitHub API 调用
```bash
# 获取最新 Release 信息
get_github_release_info() {
    local api_url="$GITHUB_API"

    local response=$(http_request "$api_url" "$NETWORK_TIMEOUT")
    if [[ $? -eq 0 && -n "$response" ]]; then
        echo "$response"
    else
        return 1
    fi
}

# 解析版本信息
parse_release_info() {
    local json_data="$1"

    # 使用简单的文本处理提取版本号
    echo "$json_data" | grep '"tag_name"' | sed 's/.*"tag_name": *"\([^"]*\)".*/\1/'
}

# 获取下载 URL
get_download_url() {
    local json_data="$1"

    # 提取 tarball_url
    echo "$json_data" | grep '"tarball_url"' | sed 's/.*"tarball_url": *"\([^"]*\)".*/\1/'
}
```

## 文件操作模块

### 1. 备份管理系统

#### 1.1 备份策略
```bash
# 备份配置
BACKUP_DIR="$HOME/.myssh_backups"
MAX_BACKUPS=5
BACKUP_TIMESTAMP_FORMAT="%Y%m%d_%H%M%S"

# 创建备份
create_backup() {
    local target_file="$1"
    local backup_name="$2"

    # 确保备份目录存在
    mkdir -p "$BACKUP_DIR"
    chmod 700 "$BACKUP_DIR"

    # 生成备份文件名
    local timestamp=$(date +"$BACKUP_TIMESTAMP_FORMAT")
    local backup_file="$BACKUP_DIR/${backup_name}_${timestamp}"

    # 执行备份
    if [[ -f "$target_file" ]]; then
        cp -p "$target_file" "$backup_file"
        chmod 600 "$backup_file"
        echo "备份已创建: $backup_file"
        echo "$backup_file"
    else
        echo "警告: 目标文件不存在: $target_file"
        return 1
    fi
}
```

### 2. 自我更新机制

#### 2.1 原子操作保证
```bash
# 原子性文件替换
atomic_file_replace() {
    local source_file="$1"
    local target_file="$2"

    # 创建临时文件
    local temp_file=$(mktemp "$(dirname "$target_file")/temp_XXXXXX")

    # 复制到临时文件
    cp "$source_file" "$temp_file"
    chmod 755 "$temp_file"

    # 原子性替换
    mv "$temp_file" "$target_file"

    echo "文件替换完成: $target_file"
}
```

## 实现细节

### 1. myssh 程序更新实现

#### 1.1 更新流程控制
```bash
# myssh 更新主函数
handle_myssh_update() {
    local check_only="$1"
    local force_update="$2"

    echo "正在检查 MySSH 程序更新..."

    # 检查权限
    if ! check_update_permissions; then
        return $E_PERMISSION_ERROR
    fi

    # 获取本地版本
    local local_version="$MYSSH_VERSION"
    echo "本地版本: $local_version"

    # 获取远程版本
    local remote_version=$(get_remote_version)
    if [[ -z "$remote_version" ]]; then
        echo "无法获取远程版本信息"
        return $E_NETWORK_ERROR
    fi

    echo "远程版本: $remote_version"

    # 版本比较
    if version_update_needed "$local_version" "$remote_version" || [[ "$force_update" == "true" ]]; then
        if [[ "$check_only" == "true" ]]; then
            echo "发现新版本: $remote_version"
            return 1
        fi

        # 确认更新
        if ! confirm_update "$local_version" "$remote_version"; then
            echo "用户取消更新"
            return $E_UPDATE_NOT_NEEDED
        fi

        # 执行更新
        perform_myssh_update "$local_version" "$remote_version"
    else
        echo "当前已是最新版本"
        return $E_UPDATE_SUCCESS
    fi
}
```

#### 1.2 更新执行核心
```bash
# 执行 myssh 更新
perform_myssh_update() {
    local current_version="$1"
    local target_version="$2"

    echo "正在更新 MySSH 程序..."
    echo "从版本 $current_version 更新到 $target_version"

    # 创建工作目录
    local work_dir=$(mktemp -d)
    mkdir -p "$work_dir"

    # 获取下载 URL
    local download_url=$(get_download_url_from_github "$target_version")
    local archive_file="$work_dir/myssh_${target_version}.tar.gz"

    # 下载源码
    if ! download_file "$download_url" "$archive_file"; then
        rm -rf "$work_dir"
        return $E_DOWNLOAD_ERROR
    fi

    # 解压源码
    local extract_dir="$work_dir/extracted"
    mkdir -p "$extract_dir"

    if ! tar -xzf "$archive_file" -C "$extract_dir"; then
        rm -rf "$work_dir"
        return $E_VERIFY_ERROR
    fi

    # 验证解压内容
    local source_dir=$(find "$extract_dir" -type d -name "MySSH-*" | head -1)
    if [[ ! -d "$source_dir" ]]; then
        rm -rf "$work_dir"
        return $E_VERIFY_ERROR
    fi

    # 验证源码完整性
    if ! validate_source_code "$source_dir"; then
        rm -rf "$work_dir"
        return $E_VERIFY_ERROR
    fi

    # 备份当前安装
    local current_myssh=$(which myssh)
    local backup_file=$(create_backup "$current_myssh" "myssh_program")

    # 安装新版本
    if install_new_version "$source_dir" "$current_myssh"; then
        # 验证安装
        if verify_myssh_installation; then
            echo "MySSH 更新完成!"
            echo "新版本: $target_version"

            # 清理工作目录
            rm -rf "$work_dir"

            return $E_UPDATE_SUCCESS
        else
            echo "新版本验证失败，正在回滚..."
            rollback_update "$backup_file" "$current_myssh"
            rm -rf "$work_dir"
            return $E_ROLLBACK_ERROR
        fi
    else
        echo "安装失败，正在回滚..."
        rollback_update "$backup_file" "$current_myssh"
        rm -rf "$work_dir"
        return $E_ROLLBACK_ERROR
    fi
}
```

## 接口设计

### 1. 命令行接口

#### 1.1 myssh 更新命令
```bash
# myssh 更新命令处理
handle_myssh_update_command() {
    local check_only=false
    local force_update=false

    # 解析参数
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --check)
                check_only=true
                shift
                ;;
            --force)
                force_update=true
                shift
                ;;
            --help)
                show_update_help
                exit 0
                ;;
            *)
                echo "未知选项: $1"
                show_update_help
                exit 1
                ;;
        esac
    done

    # 执行更新
    handle_myssh_update "$check_only" "$force_update"
    local result=$?

    # 处理结果
    case $result in
        $E_UPDATE_SUCCESS)
            echo "更新完成!"
            ;;
        $E_UPDATE_NOT_NEEDED)
            echo "无需更新"
            ;;
        $E_NETWORK_ERROR)
            echo "网络错误，请稍后重试"
            ;;
        *)
            echo "更新失败 (错误码: $result)"
            ;;
    esac

    exit $result
}

# 显示更新帮助
show_update_help() {
    cat << EOF
MySSH 更新命令:
    myssh --update [选项]

选项:
    --check             仅检查版本，不执行更新
    --force             强制更新，跳过版本比较
    --help              显示此帮助信息

示例:
    myssh --update                    # 检查并执行更新
    myssh --update --check            # 仅检查版本
    myssh --update --force            # 强制更新
EOF
}
```

## 总结

MySSH 0.1.1 版本的自动更新功能设计采用了模块化、安全性和用户友好的原则。通过清晰的职责分离（setup.sh 专注安装，myssh 专注更新），确保了系统架构的简洁性和可维护性。

### 主要特性
- **职责分离**: setup.sh 仅负责安装，myssh 负责更新
- **安全可靠**: 完整的验证、备份和回滚机制
- **用户友好**: 清晰的交互界面和进度反馈
- **跨平台兼容**: 支持 macOS 和 Linux 系统
- **网络适应性**: 支持 GitHub API 和各种网络环境

### 技术亮点
- **自我更新**: myssh 程序具备自我更新能力
- **原子操作**: 确保更新过程的原子性
- **事务性更新**: 支持事务性更新和自动回滚
- **智能缓存**: 高效的版本缓存机制

该设计为 MySSH 项目提供了完整的自动更新解决方案，为后续版本的功能扩展奠定了坚实基础。

---

**文档版本**: 1.0
**最后更新**: 2025年1月
**负责人**: MySSH 开发团队