#!/bin/bash

# =============================================================================
# MySSH 安装设置脚本
# =============================================================================
# 支持: install, uninstall, status, help 等操作

set -e

# 检测是否强制使用无颜色模式
FORCE_NO_COLOR="${FORCE_NO_COLOR:-false}"
NO_COLOR="${NO_COLOR:-false}"

# 颜色定义
if [[ "$FORCE_NO_COLOR" == "true" || "$NO_COLOR" == "true" ]]; then
    readonly RED=''
    readonly GREEN=''
    readonly YELLOW=''
    readonly BLUE=''
    readonly CYAN=''
    readonly NC=''
    readonly COLOR_SUPPORT=false
else
    readonly RED='\033[0;31m'
    readonly GREEN='\033[0;32m'
    readonly YELLOW='\033[1;33m'
    readonly BLUE='\033[0;34m'
    readonly CYAN='\033[0;36m'
    readonly NC='\033[0m'
    readonly COLOR_SUPPORT=true
fi

# 版本信息
readonly MYSSH_VERSION="0.1.2"
readonly SCRIPT_NAME="myssh"

# =============================================================================
# 工具函数
# =============================================================================

# 信息输出函数
info_msg() {
    local msg="$1"
    if [[ "$COLOR_SUPPORT" == "true" ]]; then
        echo -e "${BLUE}信息: $msg${NC}"
    else
        echo "信息: $msg"
    fi
}

success_msg() {
    local msg="$1"
    if [[ "$COLOR_SUPPORT" == "true" ]]; then
        echo -e "${GREEN}✓ $msg${NC}"
    else
        echo "✓ $msg"
    fi
}

warning_msg() {
    local msg="$1"
    if [[ "$COLOR_SUPPORT" == "true" ]]; then
        echo -e "${YELLOW}警告: $msg${NC}"
    else
        echo "警告: $msg"
    fi
}

error_exit() {
    local error_msg="$1"
    if [[ "$COLOR_SUPPORT" == "true" ]]; then
        echo -e "${RED}错误: $error_msg${NC}" >&2
    else
        echo "错误: $error_msg" >&2
    fi
    exit 1
}

# 显示帮助信息
show_help() {
    if [[ "$COLOR_SUPPORT" == "true" ]]; then
        printf "${CYAN}MySSH 安装设置工具 v${MYSSH_VERSION}${NC}\n"
        printf "\n${YELLOW}用法:${NC}\n"
        printf "  $0 <命令> [选项]\n\n"
        printf "${YELLOW}命令:${NC}\n"
        printf "  install [mode]     安装 MySSH\n"
        printf "    user              用户级安装 (默认，无需sudo)\n"
        printf "    system            系统级安装 (需要sudo)\n\n"
        printf "  uninstall         卸载 MySSH\n\n"
        printf "  status            显示安装状态\n\n"
        printf "  version           显示版本信息\n\n"
        printf "  help              显示此帮助信息\n\n"
        printf "${YELLOW}示例:${NC}\n"
        printf "  $0 install        # 用户级安装\n"
        printf "  $0 install system # 系统级安装\n"
        printf "  $0 uninstall      # 卸载\n"
        printf "  $0 status         # 查看状态\n\n"
        printf "${YELLOW}安装特性:${NC}\n"
        printf "  ✅ 完全兼容SSH命令\n"
        printf "  ✅ 别名快速连接\n"
        printf "  ✅ 跨平台支持 (macOS/Linux)\n"
        printf "  ✅ 用户配置独立管理\n"
        printf "  ✅ 安全的配置文件管理\n"
    else
        printf "MySSH 安装设置工具 v${MYSSH_VERSION}\n"
        printf "\n用法:\n"
        printf "  $0 <命令> [选项]\n\n"
        printf "命令:\n"
        printf "  install [mode]     安装 MySSH\n"
        printf "    user              用户级安装 (默认，无需sudo)\n"
        printf "    system            系统级安装 (需要sudo)\n\n"
        printf "  uninstall         卸载 MySSH\n\n"
        printf "  status            显示安装状态\n\n"
        printf "  version           显示版本信息\n\n"
        printf "  help              显示此帮助信息\n\n"
        printf "示例:\n"
        printf "  $0 install        # 用户级安装\n"
        printf "  $0 install system # 系统级安装\n"
        printf "  $0 uninstall      # 卸载\n"
        printf "  $0 status         # 查看状态\n\n"
        printf "安装特性:\n"
        printf "  ✓ 完全兼容SSH命令\n"
        printf "  ✓ 别名快速连接\n"
        printf "  ✓ 跨平台支持 (macOS/Linux)\n"
        printf "  ✓ 用户配置独立管理\n"
        printf "  ✓ 安全的配置文件管理\n"
    fi
}

# 颜色文本生成函数
color_text() {
    local color="$1"
    local text="$2"

    if [[ "$COLOR_SUPPORT" == "true" ]]; then
        case "$color" in
            "red") echo -e "${RED}${text}${NC}" ;;
            "green") echo -e "${GREEN}${text}${NC}" ;;
            "yellow") echo -e "${YELLOW}${text}${NC}" ;;
            "blue") echo -e "${BLUE}${text}${NC}" ;;
            "cyan") echo -e "${CYAN}${text}${NC}" ;;
            *) echo "$text" ;;
        esac
    else
        echo "$text"
    fi
}

# 显示版本信息
show_version() {
    echo "MySSH 安装设置工具 v$MYSSH_VERSION"
    echo "SSH配置管理工具安装脚本"
}

# =============================================================================
# 状态检查功能
# =============================================================================

# 查找已安装的myssh位置
find_myssh_installations() {
    local installations=()

    # 检查系统级安装
    if [[ -f "/usr/local/bin/myssh" ]]; then
        installations+=("system:/usr/local/bin")
    fi

    # 检查用户级安装位置
    local user_dirs=("$HOME/bin" "$HOME/.local/bin")
    for dir in "${user_dirs[@]}"; do
        if [[ -f "$dir/myssh" ]]; then
            installations+=("user:$dir")
        fi
    done

    # 检查PATH中的myssh
    if command -v myssh >/dev/null 2>&1; then
        local myssh_path
        myssh_path=$(command -v myssh)
        # 如果不在已知位置，添加到列表
        local found=false
        for installation in "${installations[@]}"; do
            local install_dir=$(echo "$installation" | cut -d':' -f2)
            if [[ "$myssh_path" == "$install_dir/myssh" ]]; then
                found=true
                break
            fi
        done
        if [[ "$found" == "false" ]]; then
            installations+=("other:$(dirname "$myssh_path")")
        fi
    fi

    echo "${installations[@]}"
}

# 检查配置文件状态
check_config_status() {
    local config_dirs=(
        "$HOME/Library/Application Support/myssh"
        "$HOME/.config/myssh"
        "$HOME/.myssh"
    )

    local found_configs=()
    for config_dir in "${config_dirs[@]}"; do
        if [[ -d "$config_dir" ]]; then
            found_configs+=("$config_dir")
        fi
    done

    printf '%s\n' "${found_configs[@]}"
}

# 检查SSH配置状态
check_ssh_config_status() {
    local ssh_config="$HOME/.ssh/config"

    if [[ -f "$ssh_config" ]] && grep -q "# myssh:" "$ssh_config"; then
        echo "true"
    else
        echo "false"
    fi
}

# 显示详细状态
show_status() {
    echo -e "${CYAN}MySSH 状态检查${NC}"
    echo ""

    # 检查安装状态
    local installations
    installations=$(find_myssh_installations)

    if [[ -z "$installations" ]]; then
        echo -e "${RED}❌ MySSH 未安装${NC}"
        echo ""
        echo -e "${BLUE}安装方法:${NC}"
        echo "  $0 install user   # 用户级安装 (推荐)"
        echo "  $0 install system # 系统级安装"
        echo ""
        return 0
    else
        echo -e "${GREEN}✅ MySSH 已安装${NC}"
        echo ""

        echo -e "${BLUE}安装位置:${NC}"
        local count=1
        for installation in $installations; do
            local install_type=$(echo "$installation" | cut -d':' -f1)
            local install_dir=$(echo "$installation" | cut -d':' -f2)
            local myssh_path="$install_dir/myssh"

            if [[ -f "$myssh_path" ]]; then
                local version=$("$myssh_path" --version 2>/dev/null | grep -o 'version [v0-9.]*' | sed 's/version v//' | cut -d' ' -f1 || echo "未知")
                echo "  $count) $install_type 安装: $install_dir (v$version)"
            else
                echo "  $count) $install_type 安装: $install_dir (文件缺失)"
            fi
            ((count++))
        done
        echo ""
    fi

    # 检查配置文件状态
    local has_config=false
    local config_dirs=(
        "$HOME/Library/Application Support/myssh"
        "$HOME/.config/myssh"
        "$HOME/.myssh"
    )

    echo -e "${BLUE}配置文件:${NC}"
    for config_dir in "${config_dirs[@]}"; do
        if [[ -d "$config_dir" ]]; then
            local config_files_count=$(find "$config_dir" -type f 2>/dev/null | wc -l)
            echo "  📁 $config_dir ($config_files_count 个文件)"
            has_config=true
        fi
    done

    if [[ "$has_config" == "false" ]]; then
        echo -e "${YELLOW}⚠️  未找到配置文件${NC}"
    fi
    echo ""

    # 检查SSH配置状态
    local has_ssh_config
    has_ssh_config=$(check_ssh_config_status)

    if [[ "$has_ssh_config" == "true" ]]; then
        echo -e "${GREEN}✅ SSH配置文件包含MySSH配置${NC}"
    else
        echo -e "${YELLOW}⚠️  SSH配置文件不包含MySSH配置${NC}"
    fi
    echo ""

    # 检查PATH状态
    if command -v myssh >/dev/null 2>&1; then
        echo -e "${GREEN}✅ MySSH 在 PATH 中${NC}"
        echo "   路径: $(command -v myssh)"
    else
        echo -e "${YELLOW}⚠️  MySSH 不在 PATH 中${NC}"
        echo "   可能需要重新加载shell配置"
    fi
    echo ""
}

# =============================================================================
# 安装功能
# =============================================================================

# 检查安装要求
check_install_requirements() {
    info_msg "检查安装要求..."

    # 检查操作系统
    local os=$(uname -s)
    if [[ "$os" != "Darwin" && "$os" != "Linux" ]]; then
        error_exit "不支持的操作系统: $os"
    fi

    # 检查SSH客户端
    if ! command -v ssh >/dev/null 2>&1; then
        error_exit "未找到SSH客户端，请先安装OpenSSH"
    fi

    # 检查bash
    if ! command -v bash >/dev/null 2>&1; then
        error_exit "未找到bash，myssh需要bash支持"
    fi

    success_msg "安装要求检查通过"
}

# 获取安装配置
get_install_config() {
    local install_mode="$1"
    local install_dir=""
    local need_sudo=false

    case "$install_mode" in
        "user")
            # 用户级安装
            if [[ -d "$HOME/bin" && ":$PATH:" == *":$HOME/bin:"* ]]; then
                install_dir="$HOME/bin"
            elif [[ -d "$HOME/.local/bin" && ":$PATH:" == *":$HOME/.local/bin:"* ]]; then
                install_dir="$HOME/.local/bin"
            else
                install_dir="$HOME/bin"
            fi
            need_sudo=false
            ;;
        "system")
            # 系统级安装
            install_dir="/usr/local/bin"
            need_sudo=true
            ;;
        *)
            error_exit "无效的安装模式: $install_mode"
            ;;
    esac

    echo "$install_dir:$need_sudo"
}

# 设置PATH（用户级安装时需要）
setup_user_path() {
    local install_dir="$1"
    local shell_rc=""

    # 检测shell类型
    if [[ -n "$ZSH_VERSION" ]] || [[ "$SHELL" == *"zsh"* ]]; then
        shell_rc="$HOME/.zshrc"
    elif [[ -n "$BASH_VERSION" ]] || [[ "$SHELL" == *"bash"* ]]; then
        if [[ "$("uname")" == "Darwin" ]]; then
            shell_rc="$HOME/.bash_profile"
        else
            shell_rc="$HOME/.bashrc"
        fi
    fi

    # 如果安装目录不在PATH中，添加到shell配置文件
    if [[ ":$PATH:" != *":$install_dir:"* && -n "$shell_rc" && -f "$shell_rc" ]]; then
        info_msg "添加 $install_dir 到 PATH"
        echo "" >> "$shell_rc"
        echo "# MySSH PATH configuration" >> "$shell_rc"
        echo "export PATH=\"$install_dir:\$PATH\"" >> "$shell_rc"
        echo "export PATH=\"$install_dir:\$PATH\""
        success_msg "已添加到 $shell_rc"
        warning_msg "请运行 'source $shell_rc' 或重新打开终端以使PATH生效"
        return 0
    elif [[ ":$PATH:" != *":$install_dir:"* ]]; then
        warning_msg "$install_dir 不在 PATH 中，请手动添加"
        echo "export PATH=\"$install_dir:\$PATH\""
        return 1
    else
        return 0
    fi
}

# 检查是否已安装
check_installed() {
    local install_dir="$1"
    local install_mode="$2"

    if [[ -f "$install_dir/$SCRIPT_NAME" ]]; then
        local installed_version=$("$install_dir/$SCRIPT_NAME" --version 2>/dev/null | grep -o 'version [v0-9.]*' | sed 's/version v//' | cut -d' ' -f1)

        # 确保版本号不为空
        if [[ -z "$installed_version" ]]; then
            installed_version="未知"
        fi

        if [[ "$installed_version" == "$MYSSH_VERSION" ]]; then
            local mode_text="用户级"
            [[ "$install_mode" == "system" ]] && mode_text="系统级"
            warning_msg "myssh $MYSSH_VERSION 已经安装 ($mode_text)"
            return 0
        else
            info_msg "发现已安装版本: $installed_version，将升级到 $MYSSH_VERSION"
            return 1
        fi
    fi
    return 1
}

# 创建备份
create_backup() {
    local install_dir="$1"
    if [[ -f "$install_dir/$SCRIPT_NAME" ]]; then
        local backup_file="$install_dir/${SCRIPT_NAME}.backup.$(date +%s)"
        cp "$install_dir/$SCRIPT_NAME" "$backup_file"
        success_msg "已创建备份: $backup_file"
    fi
}

# 执行安装
install_script() {
    local install_dir="$1"
    local need_sudo="$2"

    info_msg "安装 myssh 到 $install_dir..."

    # 创建安装目录
    if [[ "$need_sudo" == "true" ]]; then
        # 系统级安装，可能需要sudo
        if [[ ! -w "$install_dir" ]]; then
            info_msg "需要管理员权限，使用 sudo..."
            sudo mkdir -p "$install_dir" || error_exit "无法创建安装目录: $install_dir"
            sudo cp "src/$SCRIPT_NAME" "$install_dir/" || error_exit "复制脚本失败"
            sudo chmod 755 "$install_dir/$SCRIPT_NAME" || error_exit "设置权限失败"
        else
            mkdir -p "$install_dir" || error_exit "无法创建安装目录: $install_dir"
            cp "src/$SCRIPT_NAME" "$install_dir/" || error_exit "复制脚本失败"
            chmod 755 "$install_dir/$SCRIPT_NAME" || error_exit "设置权限失败"
        fi
    else
        # 用户级安装，无需sudo
        mkdir -p "$install_dir" || error_exit "无法创建安装目录: $install_dir"
        cp "src/$SCRIPT_NAME" "$install_dir/" || error_exit "复制脚本失败"
        chmod 755 "$install_dir/$SCRIPT_NAME" || error_exit "设置权限失败"
    fi

    success_msg "myssh 安装完成"
}

# 验证安装
verify_installation() {
    local install_dir="$1"
    info_msg "验证安装..."

    if "$install_dir/$SCRIPT_NAME" --test >/dev/null 2>&1; then
        success_msg "安装验证成功"
    else
        error_exit "安装验证失败"
    fi

    # 验证在PATH中
    if command -v myssh >/dev/null 2>&1; then
        success_msg "myssh 已添加到 PATH"
    else
        warning_msg "myssh 未在 PATH 中，可能需要重新加载shell配置"
    fi
}

# 安装功能主函数
do_install() {
    local install_mode="${1:-user}"

    echo -e "${CYAN}MySSH 安装程序 v${MYSSH_VERSION}${NC}"
    echo ""

    # 检查是否在正确目录
    if [[ ! -f "src/$SCRIPT_NAME" ]]; then
        error_exit "在 src/ 目录中找不到 $SCRIPT_NAME 脚本"
    fi

    # 检查安装要求
    check_install_requirements

    # 验证安装模式
    if [[ "$install_mode" != "user" && "$install_mode" != "system" ]]; then
        error_exit "无效的安装模式: $install_mode (支持: user, system)"
    fi

    # 获取安装配置
    local install_config
    install_config=$(get_install_config "$install_mode")
    local install_dir=$(echo "$install_config" | cut -d':' -f1)
    local need_sudo=$(echo "$install_config" | cut -d':' -f2)

    echo ""
    info_msg "安装配置: $install_mode 模式 -> $install_dir"
    if [[ "$need_sudo" == "true" ]]; then
        info_msg "此安装模式需要管理员权限"
    fi

    # 检查是否已安装
    if check_installed "$install_dir" "$install_mode"; then
        echo ""
        echo -e "${BLUE}myssh 已经是最新版本${NC}"
        show_status
        exit 0
    fi

    # 用户级安装时设置PATH
    if [[ "$install_mode" == "user" ]]; then
        setup_user_path "$install_dir"
        echo ""
    fi

    # 创建备份
    create_backup "$install_dir"

    # 执行安装
    install_script "$install_dir" "$need_sudo"

    # 验证安装
    verify_installation "$install_dir"

    echo ""
    success_msg "myssh $MYSSH_VERSION 安装成功！"
    echo ""
    echo -e "${BLUE}快速开始:${NC}"
    if command -v myssh >/dev/null 2>&1; then
        echo "  myssh --add          # 添加新的SSH配置"
        echo "  myssh --list         # 查看所有配置"
        echo "  myssh --help         # 查看帮助信息"
        echo "  myssh --test         # 运行自检测试"
    else
        echo "  # 需要先重新加载shell配置"
        if [[ "$install_mode" == "user" ]]; then
            echo "  source ~/.bashrc  # 或 ~/.zshrc, ~/.bash_profile"
        fi
        echo "  myssh --add"
    fi
    echo ""
}

# =============================================================================
# 卸载功能
# =============================================================================

# 检查是否需要sudo
needs_sudo() {
    local install_dir="$1"
    [[ "$install_dir" == "/usr/local/bin" ]] || [[ ! -w "$(dirname "$install_dir")" ]]
}

# 删除myssh程序文件
remove_myssh_binary() {
    local install_type="$1"
    local install_dir="$2"
    local myssh_path="$install_dir/$SCRIPT_NAME"

    if [[ ! -f "$myssh_path" ]]; then
        warning_msg "在 $myssh_path 找不到myssh文件"
        return 0
    fi

    info_msg "删除myssh程序文件: $myssh_path"

    if needs_sudo "$install_dir"; then
        sudo rm -f "$myssh_path" || error_exit "无法删除 $myssh_path (需要sudo权限)"
    else
        rm -f "$myssh_path" || error_exit "无法删除 $myssh_path"
    fi

    success_msg "已删除myssh程序文件"
}

# 清理SSH配置文件中的myssh配置
cleanup_ssh_config() {
    local ssh_config="$HOME/.ssh/config"
    local backup_file="${ssh_config}.myssh_uninstall_backup"

    if [[ ! -f "$ssh_config" ]]; then
        info_msg "SSH配置文件不存在，跳过清理"
        return 0
    fi

    # 检查是否包含myssh配置
    if ! grep -q "# myssh:" "$ssh_config"; then
        info_msg "SSH配置文件中没有myssh配置，跳过清理"
        return 0
    fi

    info_msg "清理SSH配置文件中的myssh配置..."

    # 创建备份
    cp "$ssh_config" "$backup_file"
    success_msg "已创建SSH配置备份: $backup_file"

    # 删除myssh配置块
    local temp_file=$(mktemp)
    awk '
    /^# myssh: / {
        if (!in_block) { in_block = 1; next }
    }
    /^# End myssh: / {
        if (in_block) { in_block = 0; next }
    }
    !in_block { print }
    ' "$ssh_config" > "$temp_file"

    # 检查是否有内容被删除
    local original_lines=$(wc -l < "$ssh_config")
    local cleaned_lines=$(wc -l < "$temp_file")

    if [[ $original_lines -gt $cleaned_lines ]]; then
        mv "$temp_file" "$ssh_config"
        success_msg "已清理SSH配置文件中的myssh配置块"
    else
        rm -f "$temp_file"
        warning_msg "没有找到可清理的myssh配置"
    fi
}

# 删除用户配置文件
remove_user_config() {
    local config_dirs=(
        "$HOME/Library/Application Support/myssh"
        "$HOME/.config/myssh"
        "$HOME/.myssh"
    )

    local found_config=false
    for config_dir in "${config_dirs[@]}"; do
        if [[ -d "$config_dir" ]]; then
            info_msg "删除用户配置目录: $config_dir"
            rm -rf "$config_dir"
            success_msg "已删除配置目录: $config_dir"
            found_config=true
        fi
    done

    if [[ "$found_config" == "false" ]]; then
        info_msg "没有找到用户配置文件"
    fi
}

# 清理PATH环境变量
cleanup_path() {
    local shell_configs=(
        "$HOME/.bashrc"
        "$HOME/.bash_profile"
        "$HOME/.zshrc"
        "$HOME/.profile"
    )

    local cleaned_configs=()

    for config_file in "${shell_configs[@]}"; do
        if [[ -f "$config_file" ]] && grep -q "MySSH PATH configuration" "$config_file"; then
            info_msg "清理 $config_file 中的PATH配置"

            # 创建备份
            local backup_file="${config_file}.myssh_uninstall_backup"
            cp "$config_file" "$backup_file"
            success_msg "已创建备份: $backup_file"

            # 删除MySSH PATH配置
            sed -i.tmp '/# MySSH PATH configuration/,/^export PATH=.*myssh/d' "$config_file"
            rm -f "${config_file}.tmp"

            cleaned_configs+=("$config_file")
        fi
    done

    if [[ ${#cleaned_configs[@]} -gt 0 ]]; then
        success_msg "已清理 ${#cleaned_configs[@]} 个shell配置文件中的PATH设置"
        warning_msg "请重新加载shell配置或重新打开终端以生效"
    else
        info_msg "没有找到需要清理的PATH配置"
    fi
}

# 交互式确认
confirm_uninstall() {
    local installations="$1"

    echo -e "${YELLOW}即将卸载 MySSH 及其配置${NC}"
    echo ""
    echo -e "${BLUE}找到以下安装:${NC}"

    local count=1
    for installation in $installations; do
        local install_type=$(echo "$installation" | cut -d':' -f1)
        local install_dir=$(echo "$installation" | cut -d':' -f2)
        echo "  $count) $install_type 安装: $install_dir"
        ((count++))
    done

    echo ""
    echo -e "${RED}⚠️  警告: 此操作将删除:${NC}"
    echo "  • myssh程序文件"
    echo "  • SSH配置文件中的myssh配置"
    echo "  • 用户配置文件和保存的别名"
    echo "  • shell配置中的PATH设置"
    echo ""
    echo -e "${GREEN}🔒 以下内容将被保留:${NC}"
    echo "  • SSH密钥文件 (~/.ssh/)"
    echo "  • 其他SSH配置"
    echo ""
    echo -n "确定要继续卸载吗？输入 'yes' 确认: "
    read -r confirmation

    if [[ "$confirmation" != "yes" ]]; then
        echo "卸载操作已取消"
        exit 0
    fi
}

# 卸载功能主函数
do_uninstall() {
    echo -e "${CYAN}MySSH 卸载程序 v${MYSSH_VERSION}${NC}"
    echo ""

    # 查找已安装的myssh
    local installations
    installations=$(find_myssh_installations)

    if [[ -z "$installations" ]]; then
        warning_msg "未找到已安装的myssh"
        echo "如果myssh仍然存在，请手动删除相关文件"
        exit 0
    fi

    # 交互式确认
    confirm_uninstall "$installations"

    echo ""
    info_msg "开始卸载..."

    # 删除所有找到的安装
    for installation in $installations; do
        local install_type=$(echo "$installation" | cut -d':' -f1)
        local install_dir=$(echo "$installation" | cut -d':' -f2)
        remove_myssh_binary "$install_type" "$install_dir"
    done

    # 清理SSH配置
    cleanup_ssh_config

    # 删除用户配置文件
    remove_user_config

    # 清理PATH设置
    cleanup_path

    echo ""
    success_msg "MySSH 卸载完成！"
    echo ""
    echo -e "${YELLOW}重要提醒:${NC}"
    echo "  🔒 SSH密钥文件未被删除，仍然保留在 ~/.ssh/ 目录中"
    echo "  🔒 已创建的备份文件仍然保留，可以手动删除"
    echo ""
}

# =============================================================================
# 主程序
# =============================================================================

# 主程序入口
main() {
    local command="$1"
    local option="$2"

    case "$command" in
        "install")
            do_install "$option"
            ;;
        "uninstall")
            do_uninstall
            ;;
        "status")
            show_status
            ;;
        "version"|"--version"|"-v")
            show_version
            ;;
        "help"|"--help"|"-h"|"")
            show_help
            ;;
        *)
            error_exit "未知命令: $command"
            echo "使用 '$0 help' 查看帮助信息"
            ;;
    esac
}

# 脚本入口
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi