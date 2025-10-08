#!/bin/bash

# =============================================================================
# MySSH 安装脚本
# =============================================================================

set -e

# 颜色定义
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m'

# 版本信息
readonly MYSSH_VERSION="1.0.0"

# 脚本名称
readonly SCRIPT_NAME="myssh"

# 信息输出函数
info_msg() {
    local msg="$1"
    echo -e "${BLUE}信息: $msg${NC}"
}

success_msg() {
    local msg="$1"
    echo -e "${GREEN}✓ $msg${NC}"
}

warning_msg() {
    local msg="$1"
    echo -e "${YELLOW}警告: $msg${NC}"
}

error_exit() {
    local error_msg="$1"
    echo -e "${RED}错误: $error_msg${NC}" >&2
    exit 1
}

# 检查安装要求
check_requirements() {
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

# 获取安装路径和权限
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
        local installed_version=$("$install_dir/$SCRIPT_NAME" --version 2>/dev/null | grep -o 'version [0-9.]*' | cut -d' ' -f2)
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
            sudo cp "$SCRIPT_NAME" "$install_dir/" || error_exit "复制脚本失败"
            sudo chmod 755 "$install_dir/$SCRIPT_NAME" || error_exit "设置权限失败"
        else
            mkdir -p "$install_dir" || error_exit "无法创建安装目录: $install_dir"
            cp "$SCRIPT_NAME" "$install_dir/" || error_exit "复制脚本失败"
            chmod 755 "$install_dir/$SCRIPT_NAME" || error_exit "设置权限失败"
        fi
    else
        # 用户级安装，无需sudo
        mkdir -p "$install_dir" || error_exit "无法创建安装目录: $install_dir"
        cp "$SCRIPT_NAME" "$install_dir/" || error_exit "复制脚本失败"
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

# 显示安装后信息
show_post_install_info() {
    local install_dir="$1"
    local install_mode="$2"

    echo ""
    success_msg "myssh $MYSSH_VERSION 安装成功！"
    echo ""
    echo -e "${BLUE}安装详情:${NC}"
    echo "  安装模式: $([[ "$install_mode" == "user" ]] && echo "用户级" || echo "系统级")"
    echo "  安装位置: $install_dir/myssh"
    echo ""
    echo -e "${BLUE}配置文件位置（用户独立）:${NC}"
    echo "  自定义配置: \$HOME/Library/Application Support/myssh/config (macOS)"
    echo "              \$HOME/.config/myssh/config (Linux)"
    echo "  SSH配置:     \$HOME/.ssh/config"
    echo ""
    echo -e "${YELLOW}重要说明:${NC}"
    echo "  🎯 配置文件完全用户独立，每个用户有自己的别名和连接配置"
    echo "  🔒 即便是系统级安装，不同用户的配置也是完全隔离的"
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
    echo -e "${BLUE}配置管理:${NC}"
    echo "  myssh --add          # 交互式添加配置"
    echo "  myssh GPU            # 使用别名连接"
    echo "  myssh --remove GPU   # 删除配置"
    echo ""
    echo -e "${BLUE}完全兼容SSH:${NC}"
    echo "  myssh user@host      # 基本连接"
    echo "  myssh -p 2222 user@host  # 指定端口"
    echo "  myssh -i key.pem user@host  # 使用密钥"
    echo ""
    echo -e "${YELLOW}安装优势:${NC}"
    if [[ "$install_mode" == "user" ]]; then
        echo "  ✅ 无需 sudo 权限"
        echo "  ✅ 不影响系统其他用户"
        echo "  ✅ 易于管理和卸载"
    else
        echo "  ✅ 所有用户都可以使用"
        echo "  ✅ 统一的安装位置"
        echo "  ✅ 符合系统软件标准"
    fi
    echo ""
    echo -e "${BLUE}更多信息:${NC}"
    echo "  运行 'myssh --help' 查看完整帮助"
    echo ""
}

# 用户交互选择安装模式
select_install_mode() {
    echo -e "${BLUE}请选择安装模式:${NC}"
    echo ""
    echo "1) 用户级安装 (推荐)"
    echo "   - 安装到: ~/bin 或 ~/.local/bin"
    echo "   - 无需 sudo 权限"
    echo "   - 仅当前用户可用"
    echo ""
    echo "2) 系统级安装"
    echo "   - 安装到: /usr/local/bin"
    echo "   - 需要 sudo 权限"
    echo "   - 所有用户可用"
    echo ""
    echo -n "请输入选择 (1 或 2) [默认: 1]: "
    read -r choice

    case "$choice" in
        "2"|"system")
            echo "系统级安装"
            return 0
            ;;
        "1"|"user"|"")
            echo "用户级安装"
            return 1
            ;;
        *)
            warning_msg "无效选择，使用默认用户级安装"
            return 1
            ;;
    esac
}

# 主安装流程
main() {
    echo -e "${BLUE}MySSH 安装程序 v${MYSSH_VERSION}${NC}"
    echo ""

    # 检查是否在正确目录
    if [[ ! -f "$SCRIPT_NAME" ]]; then
        error_exit "在当前目录中找不到 $SCRIPT_NAME 脚本"
    fi

    # 检查安装要求
    check_requirements

    # 支持命令行参数指定安装模式
    local install_mode="$1"
    if [[ -z "$install_mode" ]]; then
        # 交互选择安装模式
        local mode_choice
        mode_choice=$(select_install_mode)
        if [[ $mode_choice -eq 0 ]]; then
            install_mode="system"
        else
            install_mode="user"
        fi
    fi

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
        show_post_install_info "$install_dir" "$install_mode"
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

    # 显示安装后信息
    show_post_install_info "$install_dir" "$install_mode"
}

# 脚本入口
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi