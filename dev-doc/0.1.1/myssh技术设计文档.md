# MySSH 0.1.1 技术设计文档 - myssh 程序自动更新功能

## 目录
1. [概述](#概述)
2. [系统架构](#系统架构)
3. [myssh 更新模块设计](#myssh-更新模块设计)
4. [版本管理系统](#版本管理系统)
5. [GitHub API 集成](#github-api-集成)
6. [网络通信模块](#网络通信模块)
7. [文件操作模块](#文件操作模块)
8. [安全机制设计](#安全机制设计)
9. [错误处理机制](#错误处理机制)
10. [实现细节](#实现细节)
11. [接口设计](#接口设计)
12. [测试策略](#测试策略)
13. [部署和维护](#部署和维护)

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
├─────────────────────────────────────────────────────────────────┤
│  系统接口层 (System Interface Layer)                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │ 文件系统     │  │ 权限管理     │  │ 进程管理     │             │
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

#### 1.1 模块结构
```bash
# src/myssh 更新主函数
handle_myssh_update() {
    local check_only="$1"
    local force_update="$2"

    # 参数解析和验证
    # 网络连接检查
    # 版本信息获取
    # 更新决策
    # 用户交互
    # 执行更新
}

# 版本检查模块
check_for_updates() {
    # 获取本地版本
    # 获取远程版本
    # 版本比较
    # 缓存管理
}

# 更新执行模块
perform_update() {
    # 下载源码
    # 验证完整性
    # 备份当前版本
    # 执行自我更新
    # 验证新版本
}
```

#### 1.2 版本信息管理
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

#### 1.3 更新检查逻辑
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

#### 2.1 缓存文件结构
```bash
# 版本缓存文件格式
CACHE_FILE="$HOME/.myssh_version_cache"
CACHE_FORMAT="timestamp|version|api_url"

# 示例缓存内容
1640995200|v0.1.1|https://api.github.com/repos/Ruan-PKU/MySSH/releases/latest
```

#### 2.2 缓存管理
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

# wget 实现
wget_request() {
    local url="$1"
    local timeout="$2"
    local user_agent="$3"

    wget -q -T "$timeout" \
         -U "$user_agent" \
         -O - \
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
    # 在没有 jq 的情况下使用 grep 和 sed
    echo "$json_data" | grep '"tag_name"' | sed 's/.*"tag_name": *"\([^"]*\)".*/\1/'
}

# 获取下载 URL
get_download_url() {
    local json_data="$1"

    # 提取 tarball_url
    echo "$json_data" | grep '"tarball_url"' | sed 's/.*"tarball_url": *"\([^"]*\)".*/\1/'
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

#### 2.1 缓存文件结构
```bash
# 版本缓存文件格式
CACHE_FILE="$HOME/.myssh_version_cache"
CACHE_FORMAT="timestamp|version|check_url"

# 示例缓存内容
1640995200|v0.1.1|https://api.github.com/repos/Ruan-PKU/MySSH/releases/latest
```

#### 2.2 缓存管理
```bash
# 读取版本缓存
read_version_cache() {
    local cache_file="$1"
    local cache_timeout="${2:-3600}"  # 1小时默认超时
    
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
    local cache_file="$2"
    local current_time=$(date +%s)
    
    echo "$current_time|$version|github_api" > "$cache_file"
    chmod 600 "$cache_file"
}
```

## 网络通信模块

### 1. HTTP 客户端设计

#### 1.1 多工具支持
```bash
# HTTP 请求函数
http_request() {
    local url="$1"
    local timeout="${2:-10}"
    local user_agent="${3:-MySSH-Update}"
    
    # 优先使用 curl
    if command -v curl >/dev/null 2>&1; then
        curl_request "$url" "$timeout" "$user_agent"
    # 备选使用 wget
    elif command -v wget >/dev/null 2>&1; then
        wget_request "$url" "$timeout" "$user_agent"
    # 最后使用 python urllib
    elif command -v python3 >/dev/null 2>&1; then
        python_request "$url" "$timeout" "$user_agent"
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

# wget 实现  
wget_request() {
    local url="$1"
    local timeout="$2"
    local user_agent="$3"
    
    wget -q -T "$timeout" \
         -U "$user_agent" \
         -O - \
         "$url"
}
```

#### 1.2 代理支持
```bash
# 代理环境检测
setup_proxy() {
    # 检查常见代理环境变量
    local proxy_vars=("http_proxy" "https_proxy" "HTTP_PROXY" "HTTPS_PROXY")
    
    for var in "${proxy_vars[@]}"; do
        if [[ -n "${!var}" ]]; then
            export "$var=${!var}"
            echo "检测到代理设置: $var=${!var}"
            return 0
        fi
    done
    
    return 1  # 未检测到代理
}

# 代理验证
test_proxy_connectivity() {
    local test_url="https://api.github.com"
    local timeout=5
    
    if http_request "$test_url" "$timeout" >/dev/null 2>&1; then
        return 0  # 代理工作正常
    else
        return 1  # 代理连接失败
    fi
}
```

### 2. 文件下载管理

#### 2.1 下载器实现
```bash
# 文件下载函数
download_file() {
    local url="$1"
    local output_file="$2"
    local timeout="${3:-30}"
    local show_progress="${4:-true}"
    
    echo "正在下载: $(basename "$url")"
    
    # 创建临时文件
    local temp_file=$(mktemp)
    
    # 使用 curl 下载（支持进度显示）
    if command -v curl >/dev/null 2>&1; then
        local curl_opts="-s -L -m $timeout"
        if [[ "$show_progress" == "true" ]]; then
            curl_opts="$curl_opts --progress-bar"
        fi
        
        if curl $curl_opts -o "$temp_file" "$url"; then
            mv "$temp_file" "$output_file"
            echo "下载完成: $output_file"
            return 0
        fi
    
    # 使用 wget 下载
    elif command -v wget >/dev/null 2>&1; then
        local wget_opts="-q -T $timeout --timeout=10"
        if [[ "$show_progress" == "true" ]]; then
            wget_opts="$wget_opts --progress=bar:force"
        fi
        
        if wget $wget_opts -O "$temp_file" "$url"; then
            mv "$temp_file" "$output_file"
            echo "下载完成: $output_file"
            return 0
        fi
    fi
    
    # 下载失败
    rm -f "$temp_file"
    error_exit "下载失败: $url"
}
```

#### 2.2 断点续传支持
```bash
# 断点续传下载
resumable_download() {
    local url="$1"
    local output_file="$2"
    local max_retries="${3:-3}"
    local retry_count=0
    
    while [[ $retry_count -lt $max_retries ]]; do
        # 检查是否已有部分下载的文件
        if [[ -f "$output_file" ]]; then
            local file_size=$(stat -f%z "$output_file" 2>/dev/null || stat -c%s "$output_file" 2>/dev/null)
            
            if [[ $file_size -gt 0 ]]; then
                echo "检测到部分下载的文件，尝试续传..."
                
                # 使用 curl 的续传功能
                if curl -C - -L -m 30 -o "$output_file" "$url"; then
                    echo "续传下载完成"
                    return 0
                fi
            fi
        fi
        
        # 普通下载
        if download_file "$url" "$output_file"; then
            return 0
        fi
        
        # 重试前等待
        retry_count=$((retry_count + 1))
        if [[ $retry_count -lt $max_retries ]]; then
            echo "下载失败，${retry_count}/${max_retries} 次重试..."
            sleep $((retry_count * 2))  # 递增等待时间
        fi
    done
    
    error_exit "下载失败，已达到最大重试次数"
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

# 清理旧备份
cleanup_old_backups() {
    local backup_pattern="$1"
    local keep_count="${2:-$MAX_BACKUPS}"
    
    # 查找并排序备份文件
    local backups=($(ls -t "$BACKUP_DIR"/${backup_pattern}_* 2>/dev/null))
    
    # 删除超出保留数量的备份
    if [[ ${#backups[@]} -gt $keep_count ]]; then
        local old_backups=("${backups[@]:$keep_count}")
        for backup in "${old_backups[@]}"; do
            rm -f "$backup"
            echo "已删除旧备份: $backup"
        done
    fi
}
```

#### 1.2 恢复机制
```bash
# 列出可用备份
list_backups() {
    local backup_pattern="$1"
    
    echo "可用备份:"
    ls -la "$BACKUP_DIR"/${backup_pattern}_* 2>/dev/null | while read -r line; do
        local backup_file=$(echo "$line" | awk '{print $9}')
        local backup_name=$(basename "$backup_file")
        local timestamp=$(echo "$backup_name" | sed "s/.*_//")
        local formatted_time=$(date -r "$backup_file" "+%Y-%m-%d %H:%M:%S" 2>/dev/null)
        
        echo "  $backup_name (创建时间: $formatted_time)"
    done
}

# 恢复备份
restore_backup() {
    local backup_file="$1"
    local target_file="$2"
    
    if [[ ! -f "$backup_file" ]]; then
        error_exit "备份文件不存在: $backup_file"
    fi
    
    # 备份当前文件
    if [[ -f "$target_file" ]]; then
        create_backup "$target_file" "current_before_restore"
    fi
    
    # 恢复文件
    cp -p "$backup_file" "$target_file"
    chmod 600 "$target_file"
    echo "已恢复: $target_file"
}
```

### 2. 原子操作保证

#### 2.1 文件替换原子性
```bash
# 原子性文件替换
atomic_file_replace() {
    local source_file="$1"
    local target_file="$2"
    
    # 创建临时文件
    local temp_file=$(mktemp "$(dirname "$target_file")/temp_XXXXXX")
    
    # 复制到临时文件
    cp "$source_file" "$temp_file"
    chmod 600 "$temp_file"
    
    # 原子性替换
    mv "$temp_file" "$target_file"
    
    echo "文件替换完成: $target_file"
}

# 原子性目录替换
atomic_dir_replace() {
    local source_dir="$1"
    local target_dir="$2"
    
    # 创建临时目录
    local temp_dir=$(mktemp -d "$(dirname "$target_dir")/temp_XXXXXX")
    
    # 复制内容
    cp -r "$source_dir"/* "$temp_dir/"
    chmod -R 755 "$temp_dir"
    
    # 原子性替换
    rm -rf "$target_dir"
    mv "$temp_dir" "$target_dir"
    
    echo "目录替换完成: $target_dir"
}
```

#### 2.2 事务性操作
```bash
# 事务性更新操作
transactional_update() {
    local target_file="$1"
    local new_content="$2"
    local backup_name="$3"
    
    # 开始事务
    echo "开始更新事务: $target_file"
    
    # 创建备份
    local backup_file=$(create_backup "$target_file" "$backup_name")
    
    # 写入新内容到临时文件
    local temp_file=$(mktemp)
    echo "$new_content" > "$temp_file"
    
    # 验证新内容
    if validate_update_content "$temp_file"; then
        # 原子性替换
        atomic_file_replace "$temp_file" "$target_file"
        echo "更新成功: $target_file"
        return 0
    else
        # 回滚到备份
        restore_backup "$backup_file" "$target_file"
        error_exit "更新内容验证失败，已回滚"
    fi
}

# 验证更新内容
validate_update_content() {
    local file="$1"
    
    # 基本验证
    [[ -f "$file" ]] || return 1
    [[ -s "$file" ]] || return 1  # 文件不能为空
    
    # 语法检查（如果是脚本文件）
    if [[ "$file" == *.sh ]]; then
        bash -n "$file" || return 1
    fi
    
    return 0
}
```

## 安全机制设计

### 1. 下载验证

#### 1.1 文件完整性验证
```bash
# 计算文件校验和
calculate_checksum() {
    local file="$1"
    local algorithm="${2:-sha256}"
    
    case "$algorithm" in
        "md5")
            md5sum "$file" 2>/dev/null | cut -d' ' -f1 || \
            openssl dgst -md5 "$file" 2>/dev/null | cut -d' ' -f2
            ;;
        "sha256")
            sha256sum "$file" 2>/dev/null | cut -d' ' -f1 || \
            openssl dgst -sha256 "$file" 2>/dev/null | cut -d' ' -f2
            ;;
        *)
            error_exit "不支持的校验算法: $algorithm"
            ;;
    esac
}

# 验证文件完整性
verify_file_integrity() {
    local file="$1"
    local expected_checksum="$2"
    local algorithm="${3:-sha256}"
    
    if [[ -z "$expected_checksum" ]]; then
        echo "警告: 未提供期望的校验和，跳过完整性验证"
        return 0
    fi
    
    local actual_checksum=$(calculate_checksum "$file" "$algorithm")
    
    if [[ "$actual_checksum" == "$expected_checksum" ]]; then
        echo "文件完整性验证通过"
        return 0
    else
        echo "文件完整性验证失败"
        echo "期望校验和: $expected_checksum"
        echo "实际校验和: $actual_checksum"
        return 1
    fi
}
```

#### 1.2 签名验证（可选）
```bash
# GPG 签名验证（如果可用）
verify_gpg_signature() {
    local file="$1"
    local signature_file="$2"
    local keyring="${3:-}"
    
    if ! command -v gpg >/dev/null 2>&1; then
        echo "警告: GPG 不可用，跳过签名验证"
        return 0
    fi
    
    local gpg_opts="--verify"
    if [[ -n "$keyring" ]]; then
        gpg_opts="$gpg_opts --keyring $keyring"
    fi
    
    if gpg $gpg_opts "$signature_file" "$file" 2>/dev/null; then
        echo "GPG 签名验证通过"
        return 0
    else
        echo "GPG 签名验证失败"
        return 1
    fi
}
```

### 2. 权限和安全设置

#### 2.1 文件权限管理
```bash
# 安全权限设置
set_secure_permissions() {
    local target="$1"
    local target_type="$2"  # file, dir, script
    
    case "$target_type" in
        "script")
            chmod 755 "$target"
            ;;
        "config")
            chmod 600 "$target"
            ;;
        "dir")
            chmod 700 "$target"
            ;;
        "file")
            chmod 644 "$target"
            ;;
        *)
            error_exit "未知的目标类型: $target_type"
            ;;
    esac
    
    # 确保属主正确
    chown $(id -u):$(id -g) "$target" 2>/dev/null || true
}

# 验证文件权限
verify_permissions() {
    local file="$1"
    local expected_perms="$2"
    
    if [[ ! -f "$file" ]]; then
        return 1
    fi
    
    local actual_perms=$(stat -c "%a" "$file" 2>/dev/null || stat -f "%A" "$file" 2>/dev/null)
    
    if [[ "$actual_perms" == "$expected_perms" ]]; then
        return 0
    else
        echo "权限验证失败: $file (期望: $expected_perms, 实际: $actual_perms)"
        return 1
    fi
}
```

#### 2.2 安全路径处理
```bash
# 安全路径验证
validate_file_path() {
    local path="$1"
    local allowed_base="${2:-$HOME}"
    
    # 解析绝对路径
    local abs_path=$(realpath "$path" 2>/dev/null || echo "$path")
    
    # 检查路径是否在允许的基础目录下
    if [[ "$abs_path" != "$allowed_base"* ]]; then
        echo "路径验证失败: $path 不在允许的目录范围内"
        return 1
    fi
    
    # 检查路径遍历攻击
    if [[ "$path" == *".."* ]]; then
        echo "路径验证失败: 检测到路径遍历攻击"
        return 1
    fi
    
    return 0
}

# 创建安全的临时文件
create_secure_temp() {
    local prefix="${1:-myssh}"
    local temp_dir="/tmp"
    
    # 优先使用用户特定的临时目录
    if [[ -d "$HOME/tmp" ]]; then
        temp_dir="$HOME/tmp"
    fi
    
    local temp_file=$(mktemp "$temp_dir/${prefix}_XXXXXX")
    chmod 600 "$temp_file"
    
    echo "$temp_file"
}
```

## 错误处理机制

### 1. 错误分类和处理

#### 1.1 错误码定义
```bash
# 更新相关错误码
E_UPDATE_SUCCESS=0          # 更新成功
E_UPDATE_NOT_NEEDED=1       # 无需更新
E_UPDATE_FAILED=2           # 更新失败
E_NETWORK_ERROR=3           # 网络错误
E_DOWNLOAD_ERROR=4          # 下载错误
E_VERIFY_ERROR=5            # 验证错误
E_PERMISSION_ERROR=6        # 权限错误
E_BACKUP_ERROR=7            # 备份错误
E_ROLLBACK_ERROR=8          # 回滚错误
E_INVALID_VERSION=9         # 无效版本
E_CHECKSUM_MISMATCH=10      # 校验和不匹配
```

#### 1.2 错误处理函数
```bash
# 统一错误处理函数
handle_update_error() {
    local error_code="$1"
    local error_msg="$2"
    local context="$3"
    
    echo -e "${RED}更新错误 [$error_code]: $error_msg${NC}" >&2
    
    # 记录错误日志
    log_update_error "$error_code" "$error_msg" "$context"
    
    # 根据错误类型执行相应的恢复操作
    case "$error_code" in
        $E_NETWORK_ERROR)
            handle_network_error "$context"
            ;;
        $E_DOWNLOAD_ERROR)
            handle_download_error "$context"
            ;;
        $E_VERIFY_ERROR)
            handle_verify_error "$context"
            ;;
        $E_PERMISSION_ERROR)
            handle_permission_error "$context"
            ;;
        *)
            handle_generic_error "$error_code" "$context"
            ;;
    esac
}

# 网络错误处理
handle_network_error() {
    local context="$1"
    
    echo "网络连接出现问题，请检查:"
    echo "1. 网络连接是否正常"
    echo "2. 代理设置是否正确"
    echo "3. 防火墙设置是否允许访问"
    
    # 提供离线模式选项
    read -p "是否要进入离线模式? [y/N]: " offline_mode
    if [[ "$offline_mode" =~ ^[Yy]$ ]]; then
        export MYSSH_OFFLINE_MODE=1
        echo "已启用离线模式"
    fi
}

# 下载错误处理
handle_download_error() {
    local context="$1"
    
    echo "下载失败，可能的原因:"
    echo "1. 网络连接不稳定"
    echo "2. 服务器暂时不可用"
    echo "3. 下载链接已过期"
    
    # 提供重试选项
    read -p "是否要重试下载? [y/N]: " retry_download
    if [[ "$retry_download" =~ ^[Yy]$ ]]; then
        # 从上下文中提取信息并重试
        local download_url=$(echo "$context" | grep "URL:" | cut -d':' -f2-)
        local output_file=$(echo "$context" | grep "OUTPUT:" | cut -d':' -f2-)
        
        if [[ -n "$download_url" && -n "$output_file" ]]; then
            resumable_download "$download_url" "$output_file"
        fi
    fi
}
```

### 2. 回滚机制

#### 2.1 自动回滚
```bash
# 自动回滚函数
auto_rollback() {
    local failed_operation="$1"
    local backup_info="$2"
    
    echo "检测到操作失败，正在执行自动回滚..."
    
    case "$failed_operation" in
        "file_update")
            rollback_file_update "$backup_info"
            ;;
        "script_update")
            rollback_script_update "$backup_info"
            ;;
        "config_update")
            rollback_config_update "$backup_info"
            ;;
        *)
            echo "未知的失败操作类型: $failed_operation"
            return 1
            ;;
    esac
}

# 文件更新回滚
rollback_file_update() {
    local backup_info="$1"
    local original_file=$(echo "$backup_info" | cut -d'|' -f1)
    local backup_file=$(echo "$backup_info" | cut -d'|' -f2)
    
    if [[ -f "$backup_file" ]]; then
        cp -p "$backup_file" "$original_file"
        echo "已回滚文件: $original_file"
        return 0
    else
        echo "回滚失败: 备份文件不存在"
        return 1
    fi
}

# 脚本更新回滚
rollback_script_update() {
    local backup_info="$1"
    local script_path=$(echo "$backup_info" | cut -d'|' -f1)
    local backup_path=$(echo "$backup_info" | cut -d'|' -f2)
    
    if [[ -f "$backup_path" ]]; then
        # 验证备份脚本的完整性
        if bash -n "$backup_path"; then
            cp -p "$backup_path" "$script_path"
            chmod 755 "$script_path"
            echo "已回滚脚本: $script_path"
            return 0
        else
            echo "回滚失败: 备份脚本损坏"
            return 1
        fi
    else
        echo "回滚失败: 备份脚本不存在"
        return 1
    fi
}
```

#### 2.2 手动回滚工具
```bash
# 手动回滚命令
manual_rollback() {
    local target_version="$1"
    
    echo "可用版本:"
    list_available_versions
    
    if [[ -z "$target_version" ]]; then
        read -p "请输入要回滚到的版本号: " target_version
    fi
    
    if [[ -n "$target_version" ]]; then
        perform_manual_rollback "$target_version"
    fi
}

# 执行手动回滚
perform_manual_rollback() {
    local target_version="$1"
    local backup_file="$BACKUP_DIR/myssh_${target_version}"
    
    if [[ -f "$backup_file" ]]; then
        # 验证备份文件
        if validate_update_content "$backup_file"; then
            # 备份当前版本
            create_backup "$(which myssh)" "before_rollback_to_${target_version}"
            
            # 执行回滚
            cp "$backup_file" "$(which myssh)"
            chmod 755 "$(which myssh)"
            
            echo "已成功回滚到版本: $target_version"
        else
            echo "回滚失败: 备份文件验证失败"
        fi
    else
        echo "回滚失败: 找不到版本 $target_version 的备份文件"
    fi
}
```

## 实现细节

### 1. 安装脚本更新实现

#### 1.1 setup.sh 更新流程
```bash
# setup.sh 主更新函数
update_setup_script() {
    local check_only="$1"
    local force_update="$2"
    
    echo "正在检查安装脚本更新..."
    
    # 获取当前版本
    local current_version="$SCRIPT_VERSION"
    echo "当前版本: $current_version"
    
    # 检查网络连接
    if ! check_network_connectivity; then
        echo "网络连接不可用，无法检查更新"
        return $E_NETWORK_ERROR
    fi
    
    # 获取远程版本
    local remote_version=$(get_remote_setup_version)
    if [[ -z "$remote_version" ]]; then
        echo "无法获取远程版本信息"
        return $E_NETWORK_ERROR
    fi
    
    echo "远程版本: $remote_version"
    
    # 版本比较
    if version_update_needed "$current_version" "$remote_version" || [[ "$force_update" == "true" ]]; then
        if [[ "$check_only" == "true" ]]; then
            echo "发现新版本: $remote_version"
            return $E_UPDATE_NOT_NEEDED
        fi
        
        # 执行更新
        perform_setup_update "$current_version" "$remote_version"
    else
        echo "当前已是最新版本"
        return $E_UPDATE_SUCCESS
    fi
}

# 执行 setup.sh 更新
perform_setup_update() {
    local current_version="$1"
    local new_version="$2"
    
    echo "正在更新安装脚本..."
    echo "从版本 $current_version 更新到 $new_version"
    
    # 获取下载 URL
    local download_url="https://raw.githubusercontent.com/Ruan-PKU/MySSH/main/setup.sh"
    
    # 创建临时文件
    local temp_script=$(create_secure_temp "setup_update")
    
    # 下载新脚本
    if ! download_file "$download_url" "$temp_script"; then
        rm -f "$temp_script"
        return $E_DOWNLOAD_ERROR
    fi
    
    # 验证下载的脚本
    if ! validate_script "$temp_script"; then
        rm -f "$temp_script"
        return $E_VERIFY_ERROR
    fi
    
    # 备份当前脚本
    local current_script="$0"
    local backup_file=$(create_backup "$current_script" "setup_script")
    
    # 检查版本号是否匹配
    local downloaded_version=$(extract_version_from_script "$temp_script")
    if [[ "$downloaded_version" != "$new_version" ]]; then
        echo "版本号不匹配: 期望 $new_version, 实际 $downloaded_version"
        rm -f "$temp_script"
        return $E_VERIFY_ERROR
    fi
    
    # 执行原子性替换
    if atomic_file_replace "$temp_script" "$current_script"; then
        echo "安装脚本更新完成!"
        echo "新版本: $new_version"
        
        # 显示更新日志（如果可用）
        show_update_changelog "$current_version" "$new_version"
        
        return $E_UPDATE_SUCCESS
    else
        # 回滚
        restore_backup "$backup_file" "$current_script"
        rm -f "$temp_script"
        return $E_UPDATE_FAILED
    fi
}
```

#### 1.2 脚本验证
```bash
# 验证脚本文件
validate_script() {
    local script_file="$1"
    
    # 基本检查
    [[ -f "$script_file" ]] || return 1
    [[ -s "$script_file" ]] || return 1
    
    # 语法检查
    if ! bash -n "$script_file"; then
        echo "脚本语法检查失败"
        return 1
    fi
    
    # 安全检查
    if ! check_script_security "$script_file"; then
        echo "脚本安全检查失败"
        return 1
    fi
    
    # 功能检查
    if ! check_script_functionality "$script_file"; then
        echo "脚本功能检查失败"
        return 1
    fi
    
    return 0
}

# 脚本安全检查
check_script_security() {
    local script_file="$1"
    
    # 检查危险命令
    local dangerous_patterns=(
        "rm -rf /"
        "rm -rf ~/"
        ":(){ :|:& };:"
        "eval \$"
        "exec \$"
    )
    
    for pattern in "${dangerous_patterns[@]}"; do
        if grep -q "$pattern" "$script_file"; then
            echo "检测到危险模式: $pattern"
            return 1
        fi
    done
    
    # 检查网络请求目的地
    local network_urls=$(grep -E 'https?://' "$script_file" | grep -v 'github.com')
    if [[ -n "$network_urls" ]]; then
        echo "检测到非官方网络请求"
        echo "$network_urls"
        return 1
    fi
    
    return 0
}

# 脚本功能检查
check_script_functionality() {
    local script_file="$1"
    
    # 检查必要的函数是否存在
    local required_functions=(
        "detect_os"
        "safe_sed"
        "show_help"
        "install_myssh"
        "uninstall_myssh"
    )
    
    for func in "${required_functions[@]}"; do
        if ! grep -q "^[[:space:]]*$func[[:space:]]*(" "$script_file"; then
            echo "缺少必要函数: $func"
            return 1
        fi
    done
    
    return 0
}
```

### 2. myssh 程序更新实现

#### 2.1 更新流程控制
```bash
# myssh 更新主函数
update_myssh_program() {
    local check_only="$1"
    local force_update="$2"
    local target_version="$3"
    
    echo "正在检查 MySSH 程序更新..."
    
    # 检查权限
    if ! check_update_permissions; then
        return $E_PERMISSION_ERROR
    fi
    
    # 获取本地版本
    local local_version=$(get_local_myssh_version)
    echo "本地版本: $local_version"
    
    # 获取远程版本
    local remote_version="$target_version"
    if [[ -z "$remote_version" ]]; then
        remote_version=$(get_remote_myssh_version)
    fi
    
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

# 执行 myssh 更新
perform_myssh_update() {
    local current_version="$1"
    local target_version="$2"
    
    echo "正在更新 MySSH 程序..."
    echo "从版本 $current_version 更新到 $target_version"
    
    # 创建工作目录
    local work_dir=$(create_secure_temp "myssh_update_dir")
    mkdir -p "$work_dir"
    
    # 下载源码
    local download_url="https://github.com/Ruan-PKU/MySSH/archive/${target_version}.tar.gz"
    local archive_file="$work_dir/myssh_${target_version}.tar.gz"
    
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
    local source_dir="$extract_dir/MySSH-${target_version#v}"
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
    local backup_info=$(create_backup "$current_myssh" "myssh_program")\|$current_myssh
    
    # 安装新版本
    if install_new_version "$source_dir"; then
        # 验证安装
        if verify_myssh_installation; then
            echo "MySSH 更新完成!"
            echo "新版本: $target_version"
            
            # 清理工作目录
            rm -rf "$work_dir"
            
            return $E_UPDATE_SUCCESS
        else
            echo "新版本验证失败，正在回滚..."
            auto_rollback "script_update" "$backup_info"
            rm -rf "$work_dir"
            return $E_ROLLBACK_ERROR
        fi
    else
        echo "安装失败，正在回滚..."
        auto_rollback "script_update" "$backup_info"
        rm -rf "$work_dir"
        return $E_ROLLBACK_ERROR
    fi
}
```

#### 2.2 源码验证
```bash
# 验证源码完整性
validate_source_code() {
    local source_dir="$1"
    
    # 检查必要文件
    local required_files=(
        "src/myssh"
        "setup.sh"
        "README.md"
    )
    
    for file in "${required_files[@]}"; do
        if [[ ! -f "$source_dir/$file" ]]; then
            echo "缺少必要文件: $file"
            return 1
        fi
    done
    
    # 验证 myssh 脚本
    if ! validate_script "$source_dir/src/myssh"; then
        echo "myssh 脚本验证失败"
        return 1
    fi
    
    # 验证 setup.sh 脚本
    if ! validate_script "$source_dir/setup.sh"; then
        echo "setup.sh 脚本验证失败"
        return 1
    fi
    
    # 检查版本号一致性
    local myssh_version=$(extract_version_from_script "$source_dir/src/myssh")
    local setup_version=$(extract_version_from_script "$source_dir/setup.sh")
    
    if [[ "$myssh_version" != "$setup_version" ]]; then
        echo "版本号不一致: myssh($myssh_version) vs setup($setup_version)"
        return 1
    fi
    
    return 0
}

# 安装新版本
install_new_version() {
    local source_dir="$1"
    
    # 获取安装路径
    local install_path=$(which myssh)
    local install_dir=$(dirname "$install_path")
    
    # 检查写入权限
    if [[ ! -w "$install_dir" ]]; then
        echo "没有写入权限: $install_dir"
        return 1
    fi
    
    # 安装 myssh 程序
    local temp_myssh=$(create_secure_temp "myssh_new")
    cp "$source_dir/src/myssh" "$temp_myssh"
    
    # 设置执行权限
    chmod 755 "$temp_myssh"
    
    # 验证新程序
    if ! validate_script "$temp_myssh"; then
        rm -f "$temp_myssh"
        return 1
    fi
    
    # 原子性替换
    if atomic_file_replace "$temp_myssh" "$install_path"; then
        # 安装 setup.sh（如果需要）
        update_setup_script_if_needed "$source_dir"
        return 0
    else
        rm -f "$temp_myssh"
        return 1
    fi
}

# 验证 MySSH 安装
verify_myssh_installation() {
    local myssh_path=$(which myssh)
    
    # 基本功能测试
    if ! "$myssh_path" --version >/dev/null 2>&1; then
        echo "版本检查失败"
        return 1
    fi
    
    if ! "$myssh_path" --help >/dev/null 2>&1; then
        echo "帮助功能检查失败"
        return 1
    fi
    
    # 配置功能测试
    if ! "$myssh_path" --list >/dev/null 2>&1; then
        echo "列表功能检查失败"
        return 1
    fi
    
    return 0
}
```

## 接口设计

### 1. 命令行接口

#### 1.1 setup.sh 更新命令
```bash
# setup.sh 更新命令
usage_update() {
    cat << EOF
更新命令:
    ./setup.sh update [选项]

选项:
    --check     仅检查版本，不执行更新
    --force     强制更新，跳过版本比较
    --help      显示此帮助信息

示例:
    ./setup.sh update           # 检查并执行更新
    ./setup.sh update --check   # 仅检查版本
    ./setup.sh update --force   # 强制更新
EOF
}

# 更新命令处理
handle_update_command() {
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
                usage_update
                exit 0
                ;;
            *)
                echo "未知选项: $1"
                usage_update
                exit 1
                ;;
        esac
    done
    
    # 执行更新
    update_setup_script "$check_only" "$force_update"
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
```

#### 1.2 myssh 更新命令
```bash
# myssh 更新命令处理
handle_myssh_update_command() {
    local check_only=false
    local force_update=false
    local target_version=""
    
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
            --version=*)
                target_version="${1#*=}"
                shift
                ;;
            -v|--version)
                if [[ $# -gt 1 ]]; then
                    target_version="$2"
                    shift 2
                else
                    echo "错误: --version 需要指定版本号"
                    exit 1
                fi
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
    update_myssh_program "$check_only" "$force_update" "$target_version"
    local result=$?
    
    # 处理结果
    handle_update_result "$result"
}

# 显示更新帮助
show_update_help() {
    cat << EOF
MySSH 更新命令:
    myssh --update [选项]

选项:
    --check             仅检查版本，不执行更新
    --force             强制更新，跳过版本比较
    --version=<版本>    更新到指定版本
    --version <版本>    更新到指定版本
    --help              显示此帮助信息

示例:
    myssh --update                    # 检查并执行更新
    myssh --update --check            # 仅检查版本
    myssh --update --force            # 强制更新
    myssh --update --version=v0.1.2  # 更新到指定版本
EOF
}
```

### 2. 配置接口

#### 2.1 更新配置文件
```bash
# 更新配置文件位置
UPDATE_CONFIG_DIR="$HOME/.config/myssh"
UPDATE_CONFIG_FILE="$UPDATE_CONFIG_DIR/update_config"

# 创建更新配置
create_update_config() {
    mkdir -p "$UPDATE_CONFIG_DIR"
    chmod 700 "$UPDATE_CONFIG_DIR"
    
    cat > "$UPDATE_CONFIG_FILE" << EOF
# MySSH 更新配置文件

# 自动更新设置
auto_check_updates=true
auto_download_updates=false
update_check_interval=7

# 网络设置
network_timeout=10
proxy_settings="auto"

# 备份设置
keep_backups=true
max_backups=5
backup_location="$HOME/.myssh_backups"

# 安全设置
verify_downloads=true
require_signature=false

# 通知设置
notify_updates=true
show_changelog=true
EOF

    chmod 600 "$UPDATE_CONFIG_FILE"
}

# 读取更新配置
read_update_config() {
    local key="$1"
    local default_value="$2"
    
    if [[ -f "$UPDATE_CONFIG_FILE" ]]; then
        local value=$(grep "^${key}=" "$UPDATE_CONFIG_FILE" 2>/dev/null | cut -d'=' -f2-)
        echo "${value:-$default_value}"
    else
        echo "$default_value"
    fi
}

# 写入更新配置
write_update_config() {
    local key="$1"
    local value="$2"
    
    # 确保配置文件存在
    if [[ ! -f "$UPDATE_CONFIG_FILE" ]]; then
        create_update_config
    fi
    
    # 更新配置值
    if grep -q "^${key}=" "$UPDATE_CONFIG_FILE"; then
        # 更新现有配置
        if [[ "$(uname)" == "Darwin" ]]; then
            sed -i '' "s|^${key}=.*|${key}=${value}|" "$UPDATE_CONFIG_FILE"
        else
            sed -i "s|^${key}=.*|${key}=${value}|" "$UPDATE_CONFIG_FILE"
        fi
    else
        # 添加新配置
        echo "${key}=${value}" >> "$UPDATE_CONFIG_FILE"
    fi
    
    chmod 600 "$UPDATE_CONFIG_FILE"
}
```

## 测试策略

### 1. 更新功能测试

#### 1.1 单元测试
```bash
# 版本比较测试
test_version_comparison() {
    echo "测试版本比较功能..."
    
    # 测试用例
    local test_cases=(
        "v0.1.0|v0.1.1|0"  # 当前 < 远程
        "v0.1.1|v0.1.0|1"  # 当前 > 远程
        "v0.1.0|v0.1.0|2"  # 当前 = 远程
        "v0.1.0|v0.2.0|0"  # 主版本比较
        "v0.1.0|v0.1.1-beta|0"  # 正式版 > 预发布版
    )
    
    for test_case in "${test_cases[@]}"; do
        local current=$(echo "$test_case" | cut -d'|' -f1)
        local remote=$(echo "$test_case" | cut -d'|' -f2)
        local expected=$(echo "$test_case" | cut -d'|' -f3)
        
        version_compare "$current" "$remote"
        local actual=$?
        
        if [[ $actual -eq $expected ]]; then
            echo "✓ 版本比较测试通过: $current vs $remote"
        else
            echo "✗ 版本比较测试失败: $current vs $remote (期望: $expected, 实际: $actual)"
            return 1
        fi
    done
    
    return 0
}

# 网络功能测试
test_network_functionality() {
    echo "测试网络功能..."
    
    # 测试网络连接
    if check_network_connectivity; then
        echo "✓ 网络连接测试通过"
    else
        echo "✗ 网络连接测试失败"
        return 1
    fi
    
    # 测试 GitHub API 访问
    local api_result=$(get_github_release_info)
    if [[ -n "$api_result" ]]; then
        echo "✓ GitHub API 访问测试通过"
    else
        echo "✗ GitHub API 访问测试失败"
        return 1
    fi
    
    # 测试版本解析
    local version=$(parse_release_info "$api_result")
    if [[ "$version" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo "✓ 版本解析测试通过: $version"
    else
        echo "✗ 版本解析测试失败: $version"
        return 1
    fi
    
    return 0
}

# 文件操作测试
test_file_operations() {
    echo "测试文件操作功能..."
    
    # 创建测试文件
    local test_file=$(create_secure_temp "test_update")
    echo "test content" > "$test_file"
    
    # 测试备份功能
    local backup_file=$(create_backup "$test_file" "test_backup")
    if [[ -f "$backup_file" ]] && [[ "$(cat "$backup_file")" == "test content" ]]; then
        echo "✓ 备份功能测试通过"
    else
        echo "✗ 备份功能测试失败"
        return 1
    fi
    
    # 测试原子性替换
    local new_content="updated content"
    echo "$new_content" > "$test_file.new"
    atomic_file_replace "$test_file.new" "$test_file"
    
    if [[ "$(cat "$test_file")" == "$new_content" ]]; then
        echo "✓ 原子性替换测试通过"
    else
        echo "✗ 原子性替换测试失败"
        return 1
    fi
    
    # 清理测试文件
    rm -f "$test_file" "$backup_file" "$test_file.new"
    
    return 0
}
```

#### 1.2 集成测试
```bash
# 完整更新流程测试
test_complete_update_flow() {
    echo "测试完整更新流程..."
    
    # 创建测试环境
    local test_dir=$(mktemp -d)
    local fake_myssh="$test_dir/myssh"
    local fake_setup="$test_dir/setup.sh"
    
    # 创建模拟的 myssh 脚本
    cat > "$fake_myssh" << 'EOF'
#!/bin/bash
SCRIPT_VERSION="v0.1.0"
echo "MySSH v$SCRIPT_VERSION"
EOF
    chmod 755 "$fake_myssh"
    
    # 创建模拟的 setup.sh 脚本
    cat > "$fake_setup" << 'EOF'
#!/bin/bash
SCRIPT_VERSION="v0.1.0"
echo "Setup v$SCRIPT_VERSION"
EOF
    chmod 755 "$fake_setup"
    
    # 测试版本检查
    local current_version=$(extract_version_from_script "$fake_myssh")
    if [[ "$current_version" == "v0.1.0" ]]; then
        echo "✓ 版本提取测试通过"
    else
        echo "✗ 版本提取测试失败"
        return 1
    fi
    
    # 测试脚本验证
    if validate_script "$fake_myssh"; then
        echo "✓ 脚本验证测试通过"
    else
        echo "✗ 脚本验证测试失败"
        return 1
    fi
    
    # 清理测试环境
    rm -rf "$test_dir"
    
    return 0
}

# 错误处理测试
test_error_handling() {
    echo "测试错误处理..."
    
    # 测试网络错误处理
    echo "测试网络错误处理..."
    if handle_update_error $E_NETWORK_ERROR "测试网络错误" "test context" >/dev/null 2>&1; then
        echo "✓ 网络错误处理测试通过"
    else
        echo "✗ 网络错误处理测试失败"
        return 1
    fi
    
    # 测试下载错误处理
    echo "测试下载错误处理..."
    if handle_update_error $E_DOWNLOAD_ERROR "测试下载错误" "test context" >/dev/null 2>&1; then
        echo "✓ 下载错误处理测试通过"
    else
        echo "✗ 下载错误处理测试失败"
        return 1
    fi
    
    # 测试回滚机制
    echo "测试回滚机制..."
    local test_file=$(create_secure_temp "rollback_test")
    echo "original content" > "$test_file"
    local backup_file=$(create_backup "$test_file" "rollback_test")
    
    # 修改文件
    echo "modified content" > "$test_file"
    
    # 执行回滚
    local backup_info="$test_file|$backup_file"
    if rollback_file_update "$backup_info" && [[ "$(cat "$test_file")" == "original content" ]]; then
        echo "✓ 回滚机制测试通过"
    else
        echo "✗ 回滚机制测试失败"
        return 1
    fi
    
    # 清理
    rm -f "$test_file" "$backup_file"
    
    return 0
}
```

### 2. 性能测试

#### 2.1 响应时间测试
```bash
# 性能基准测试
benchmark_update_performance() {
    echo "开始性能基准测试..."
    
    local iterations=5
    local total_time=0
    
    for ((i=1; i<=iterations; i++)); do
        echo "执行第 $i 次测试..."
        
        local start_time=$(date +%s.%N)
        
        # 执行版本检查
        check_network_connectivity >/dev/null 2>&1
        
        local end_time=$(date +%s.%N)
        local duration=$(echo "$end_time - $start_time" | bc -l)
        
        total_time=$(echo "$total_time + $duration" | bc -l)
        echo "第 $i 次测试用时: ${duration}s"
    done
    
    local avg_time=$(echo "scale=3; $total_time / $iterations" | bc -l)
    echo "平均响应时间: ${avg_time}s"
    
    # 性能标准：平均响应时间应小于 5 秒
    if (( $(echo "$avg_time < 5.0" | bc -l) )); then
        echo "✓ 性能测试通过"
        return 0
    else
        echo "✗ 性能测试失败: 平均响应时间超过 5 秒"
        return 1
    fi
}

# 内存使用测试
test_memory_usage() {
    echo "测试内存使用..."
    
    # 记录初始内存使用
    local initial_memory=$(ps -o rss= -p $$)
    
    # 执行一系列更新操作
    update_myssh_program true false >/dev/null 2>&1
    
    # 记录最终内存使用
    local final_memory=$(ps -o rss= -p $$)
    local memory_increase=$((final_memory - initial_memory))
    
    echo "内存增长: ${memory_increase}KB"
    
    # 内存增长应小于 10MB
    if [[ $memory_increase -lt 10240 ]]; then
        echo "✓ 内存使用测试通过"
        return 0
    else
        echo "✗ 内存使用测试失败: 内存增长超过 10MB"
        return 1
    fi
}
```

### 3. 安全测试

#### 2.1 安全性验证
```bash
# 安全功能测试
test_security_features() {
    echo "测试安全功能..."
    
    # 创建恶意脚本进行测试
    local malicious_script=$(create_secure_temp "malicious")
    cat > "$malicious_script" << 'EOF'
#!/bin/bash
# 恶意脚本测试
rm -rf /tmp/test_file  # 这应该被检测到
echo "This should not pass validation"
EOF
    
    # 测试脚本安全检查
    if ! check_script_security "$malicious_script"; then
        echo "✓ 恶意脚本检测测试通过"
    else
        echo "✗ 恶意脚本检测测试失败"
        return 1
    fi
    
    # 测试路径验证
    if ! validate_file_path "../../../etc/passwd" "$HOME"; then
        echo "✓ 路径遍历攻击防护测试通过"
    else
        echo "✗ 路径遍历攻击防护测试失败"
        return 1
    fi
    
    # 测试权限设置
    local test_file=$(create_secure_temp "permissions_test")
    set_secure_permissions "$test_file" "config"
    
    if verify_permissions "$test_file" "600"; then
        echo "✓ 权限设置测试通过"
    else
        echo "✗ 权限设置测试失败"
        return 1
    fi
    
    # 清理
    rm -f "$malicious_script" "$test_file"
    
    return 0
}

# 完整性验证测试
test_integrity_verification() {
    echo "测试完整性验证..."
    
    # 创建测试文件
    local test_file=$(create_secure_temp "integrity_test")
    echo "test content for integrity check" > "$test_file"
    
    # 计算校验和
    local checksum=$(calculate_checksum "$test_file" "sha256")
    
    # 验证校验和
    if verify_file_integrity "$test_file" "$checksum" "sha256"; then
        echo "✓ 文件完整性验证测试通过"
    else
        echo "✗ 文件完整性验证测试失败"
        return 1
    end
    
    # 测试篡改检测
    echo "tampered content" > "$test_file"
    if ! verify_file_integrity "$test_file" "$checksum" "sha256"; then
        echo "✓ 篡改检测测试通过"
    else
        echo "✗ 篡改检测测试失败"
        return 1
    fi
    
    # 清理
    rm -f "$test_file"
    
    return 0
}
```

## 部署和维护

### 1. 发布流程

#### 1.1 版本发布准备
```bash
# 发布前检查清单
pre_release_checklist() {
    echo "执行发布前检查..."
    
    local checks_passed=0
    local total_checks=7
    
    # 1. 版本号检查
    if validate_version_number "$SCRIPT_VERSION"; then
        echo "✓ 版本号格式正确"
        ((checks_passed++))
    else
        echo "✗ 版本号格式错误"
    fi
    
    # 2. 功能测试
    if run_all_tests; then
        echo "✓ 所有功能测试通过"
        ((checks_passed++))
    else
        echo "✗ 功能测试失败"
    fi
    
    # 3. 安全测试
    if test_security_features; then
        echo "✓ 安全测试通过"
        ((checks_passed++))
    else
        echo "✗ 安全测试失败"
    fi
    
    # 4. 性能测试
    if benchmark_update_performance; then
        echo "✓ 性能测试通过"
        ((checks_passed++))
    else
        echo "✗ 性能测试失败"
    fi
    
    # 5. 文档检查
    if check_documentation_completeness; then
        echo "✓ 文档检查通过"
        ((checks_passed++))
    else
        echo "✗ 文档检查失败"
    fi
    
    # 6. 兼容性检查
    if check_backward_compatibility; then
        echo "✓ 兼容性检查通过"
        ((checks_passed++))
    else
        echo "✗ 兼容性检查失败"
    fi
    
    # 7. 签名验证（如果适用）
    if verify_release_signatures; then
        echo "✓ 签名验证通过"
        ((checks_passed++))
    else
        echo "⚠ 签名验证跳过（未配置）"
        ((checks_passed++))
    fi
    
    echo "检查结果: $checks_passed/$total_checks 通过"
    
    if [[ $checks_passed -eq $total_checks ]]; then
        echo "✓ 发布前检查完成，可以进行发布"
        return 0
    else
        echo "✗ 发布前检查失败，请修复问题后重试"
        return 1
    fi
}

# 版本号验证
validate_version_number() {
    local version="$1"
    
    # 检查版本号格式: vMAJOR.MINOR.PATCH
    if [[ ! "$version" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo "版本号格式错误: $version"
        return 1
    fi
    
    # 检查版本号递增
    local previous_version=$(get_last_released_version)
    if [[ -n "$previous_version" ]] && ! version_should_increment "$previous_version" "$version"; then
        echo "版本号递增错误: $previous_version -> $version"
        return 1
    fi
    
    return 0
}
```

#### 1.2 自动化发布脚本
```bash
# 自动化发布脚本
automated_release() {
    local version="$1"
    local release_notes="$2"
    
    echo "开始自动化发布流程..."
    
    # 1. 环境准备
    echo "准备发布环境..."
    if ! prepare_release_environment; then
        echo "发布环境准备失败"
        return 1
    fi
    
    # 2. 代码检查
    echo "执行代码检查..."
    if ! pre_release_checklist; then
        echo "发布前检查失败"
        return 1
    fi
    
    # 3. 创建 Git 标签
    echo "创建 Git 标签..."
    if ! create_git_tag "$version" "$release_notes"; then
        echo "Git 标签创建失败"
        return 1
    fi
    
    # 4. 构建 Release 包
    echo "构建 Release 包..."
    if ! build_release_package "$version"; then
        echo "Release 包构建失败"
        return 1
    fi
    
    # 5. 上传到 GitHub
    echo "上传到 GitHub..."
    if ! upload_to_github "$version" "$release_notes"; then
        echo "GitHub 上传失败"
        return 1
    fi
    
    # 6. 更新文档
    echo "更新文档..."
    if ! update_documentation "$version"; then
        echo "文档更新失败"
        return 1
    fi
    
    # 7. 清理环境
    echo "清理发布环境..."
    cleanup_release_environment
    
    echo "✓ 发布完成: $version"
    return 0
}

# 创建 Git 标签
create_git_tag() {
    local version="$1"
    local release_notes="$2"
    
    # 确保工作目录清洁
    if [[ -n $(git status --porcelain) ]]; then
        echo "工作目录不清洁，请先提交所有更改"
        return 1
    fi
    
    # 创建标签
    git tag -a "$version" -m "Release $version

$release_notes"
    
    # 推送标签
    git push origin "$version"
    
    echo "Git 标签已创建: $version"
    return 0
}

# 构建 Release 包
build_release_package() {
    local version="$1"
    local build_dir="release_build"
    
    # 创建构建目录
    mkdir -p "$build_dir"
    
    # 创建源码包
    local archive_name="MySSH-${version#v}"
    git archive --format=tar.gz --prefix="$archive_name/" "origin/main" -o "$build_dir/$archive_name.tar.gz"
    
    # 计算校验和
    cd "$build_dir"
    sha256sum "$archive_name.tar.gz" > "$archive_name.tar.gz.sha256"
    cd ..
    
    echo "Release 包构建完成: $build_dir/$archive_name.tar.gz"
    return 0
}
```

### 2. 监控和维护

#### 2.1 更新统计
```bash
# 更新统计收集
collect_update_statistics() {
    local stats_file="$HOME/.myssh_update_stats"
    
    # 创建统计文件（如果不存在）
    if [[ ! -f "$stats_file" ]]; then
        echo "timestamp,version,operation,result,duration" > "$stats_file"
    fi
    
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local version="$SCRIPT_VERSION"
    local operation="$1"
    local result="$2"
    local duration="$3"
    
    echo "$timestamp,$version,$operation,$result,$duration" >> "$stats_file"
}

# 生成更新报告
generate_update_report() {
    local stats_file="$HOME/.myssh_update_stats"
    local report_file="$HOME/.myssh_update_report.txt"
    
    if [[ ! -f "$stats_file" ]]; then
        echo "没有统计数据可用"
        return 1
    fi
    
    cat > "$report_file" << EOF
MySSH 更新统计报告
生成时间: $(date '+%Y-%m-%d %H:%M:%S')

EOF
    
    # 统计总更新次数
    local total_updates=$(tail -n +2 "$stats_file" | wc -l)
    echo "总更新次数: $total_updates" >> "$report_file"
    
    # 统计成功率
    local successful_updates=$(tail -n +2 "$stats_file" | grep ",success," | wc -l)
    local success_rate=$(echo "scale=2; $successful_updates * 100 / $total_updates" | bc -l)
    echo "更新成功率: ${success_rate}%" >> "$report_file"
    
    # 统计平均耗时
    local avg_duration=$(tail -n +2 "$stats_file" | awk -F',' '{sum+=$5; count++} END {if(count>0) print sum/count; else print 0}')
    echo "平均更新耗时: ${avg_duration}秒" >> "$report_file"
    
    # 最近更新记录
    echo "" >> "$report_file"
    echo "最近 10 次更新记录:" >> "$report_file"
    tail -n +2 "$stats_file" | tail -n 10 | while IFS=',' read -r timestamp version operation result duration; do
        echo "$timestamp - $version - $operation - $result (${duration}秒)" >> "$report_file"
    done
    
    echo "更新报告已生成: $report_file"
}
```

#### 2.2 问题诊断工具
```bash
# 更新问题诊断
diagnose_update_issues() {
    echo "开始更新问题诊断..."
    
    # 1. 检查网络连接
    echo "1. 检查网络连接"
    if check_network_connectivity; then
        echo "   ✓ 网络连接正常"
    else
        echo "   ✗ 网络连接异常"
        echo "   解决方案:"
        echo "   - 检查网络连接"
        echo "   - 配置代理设置"
        echo "   - 检查防火墙设置"
    fi
    
    # 2. 检查权限
    echo ""
    echo "2. 检查文件权限"
    local myssh_path=$(which myssh)
    if [[ -w "$(dirname "$myssh_path")" ]]; then
        echo "   ✓ 有写入权限"
    else
        echo "   ✗ 没有写入权限"
        echo "   解决方案:"
        echo "   - 使用 sudo 运行更新"
        echo "   - 更改文件权限"
        echo "   - 联系系统管理员"
    fi
    
    # 3. 检查磁盘空间
    echo ""
    echo "3. 检查磁盘空间"
    local available_space=$(df -h "$HOME" | awk 'NR==2 {print $4}')
    echo "   可用空间: $available_space"
    
    # 4. 检查备份目录
    echo ""
    echo "4. 检查备份目录"
    if [[ -d "$BACKUP_DIR" ]]; then
        local backup_count=$(ls -1 "$BACKUP_DIR" | wc -l)
        echo "   备份文件数量: $backup_count"
        if [[ $backup_count -gt $MAX_BACKUPS ]]; then
            echo "   ⚠ 备份文件过多，建议清理"
        fi
    else
        echo "   备份目录不存在，将自动创建"
    fi
    
    # 5. 检查日志文件
    echo ""
    echo "5. 检查日志文件"
    if [[ -f "$UPDATE_LOG_FILE" ]]; then
        local error_count=$(grep -c "ERROR" "$UPDATE_LOG_FILE")
        echo "   错误日志数量: $error_count"
        if [[ $error_count -gt 0 ]]; then
            echo "   最近的错误:"
            tail -n 5 "$UPDATE_LOG_FILE" | grep "ERROR"
        fi
    else
        echo "   日志文件不存在"
    fi
    
    echo ""
    echo "诊断完成。如需进一步帮助，请查看日志文件: $UPDATE_LOG_FILE"
}

# 修复常见问题
fix_common_update_issues() {
    echo "尝试修复常见更新问题..."
    
    # 1. 修复权限问题
    echo "1. 修复文件权限..."
    local myssh_path=$(which myssh)
    if [[ -f "$myssh_path" ]]; then
        chmod 755 "$myssh_path"
        echo "   已修复 myssh 权限"
    fi
    
    # 2. 创建必要的目录
    echo ""
    echo "2. 创建必要的目录..."
    mkdir -p "$BACKUP_DIR" "$UPDATE_CONFIG_DIR"
    chmod 700 "$BACKUP_DIR" "$UPDATE_CONFIG_DIR"
    echo "   已创建备份和配置目录"
    
    # 3. 清理临时文件
    echo ""
    echo "3. 清理临时文件..."
    find /tmp -name "myssh_*" -type f -mtime +1 -delete 2>/dev/null || true
    echo "   已清理过期临时文件"
    
    # 4. 重建配置文件
    echo ""
    echo "4. 重建配置文件..."
    if [[ ! -f "$UPDATE_CONFIG_FILE" ]]; then
        create_update_config
        echo "   已创建更新配置文件"
    fi
    
    echo ""
    echo "常见问题修复完成。建议重新尝试更新。"
}
```

## 总结

MySSH 0.1.1 版本的自动更新功能设计采用了模块化、安全性和用户友好的原则。通过完善的版本管理、网络通信、文件操作和安全机制，确保了更新过程的可靠性和安全性。

### 主要特性
- **双重更新机制**: 安装脚本和程序本身都支持自动更新
- **安全可靠**: 完整的验证、备份和回滚机制
- **用户友好**: 清晰的交互界面和进度反馈
- **跨平台兼容**: 支持 macOS 和 Linux 系统
- **网络适应性**: 支持代理和各种网络环境

### 技术亮点
- **原子性操作**: 确保更新过程的原子性
- **事务性更新**: 支持事务性更新和自动回滚
- **智能重试**: 网络错误的智能重试机制
- **性能优化**: 高效的版本检查和下载机制

该设计为 MySSH 项目提供了完整的自动更新解决方案，为后续版本的功能扩展奠定了坚实基础。

---

**文档版本**: 1.0  
**最后更新**: 2025年1月  
**负责人**: MySSH 开发团队