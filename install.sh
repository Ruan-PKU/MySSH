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

# 安装路径
readonly INSTALL_DIR="/usr/local/bin"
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

# 检查是否已安装
check_installed() {
    if [[ -f "$INSTALL_DIR/$SCRIPT_NAME" ]]; then
        local installed_version=$("$INSTALL_DIR/$SCRIPT_NAME" --version 2>/dev/null | grep -o 'version [0-9.]*' | cut -d' ' -f2)
        if [[ "$installed_version" == "$MYSSH_VERSION" ]]; then
            warning_msg "myssh $MYSSH_VERSION 已经安装"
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
    if [[ -f "$INSTALL_DIR/$SCRIPT_NAME" ]]; then
        local backup_file="$INSTALL_DIR/${SCRIPT_NAME}.backup.$(date +%s)"
        cp "$INSTALL_DIR/$SCRIPT_NAME" "$backup_file"
        success_msg "已创建备份: $backup_file"
    fi
}

# 执行安装
install_script() {
    info_msg "安装 myssh 到 $INSTALL_DIR..."

    # 检查安装目录权限
    if [[ ! -w "$INSTALL_DIR" ]]; then
        error_exit "没有写入权限: $INSTALL_DIR，请使用 sudo 运行此脚本"
    fi

    # 复制脚本
    cp "$SCRIPT_NAME" "$INSTALL_DIR/" || error_exit "复制脚本失败"

    # 设置执行权限
    chmod 755 "$INSTALL_DIR/$SCRIPT_NAME" || error_exit "设置权限失败"

    success_msg "myssh 安装完成"
}

# 验证安装
verify_installation() {
    info_msg "验证安装..."

    if "$INSTALL_DIR/$SCRIPT_NAME" --test >/dev/null 2>&1; then
        success_msg "安装验证成功"
    else
        error_exit "安装验证失败"
    fi
}

# 显示安装后信息
show_post_install_info() {
    echo ""
    success_msg "myssh $MYSSH_VERSION 安装成功！"
    echo ""
    echo -e "${BLUE}快速开始:${NC}"
    echo "  myssh --add          # 添加新的SSH配置"
    echo "  myssh --list         # 查看所有配置"
    echo "  myssh --help         # 查看帮助信息"
    echo "  myssh --test         # 运行自检测试"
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
    echo -e "${YELLOW}注意:${NC} myssh 完全兼容所有SSH命令和参数"
    echo ""
    echo -e "${BLUE}配置文件位置:${NC}"
    echo "  自定义配置: ~/Library/Application Support/myssh/config"
    echo "  SSH配置:     ~/.ssh/config"
    echo ""
    echo -e "${BLUE}更多信息:${NC}"
    echo "  运行 'myssh --help' 查看完整帮助"
    echo ""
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

    # 检查是否已安装
    if check_installed; then
        echo ""
        echo -e "${BLUE}myssh 已经是最新版本${NC}"
        show_post_install_info
        exit 0
    fi

    # 创建备份
    create_backup

    # 执行安装
    install_script

    # 验证安装
    verify_installation

    # 显示安装后信息
    show_post_install_info
}

# 脚本入口
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi