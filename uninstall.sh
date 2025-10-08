#!/bin/bash

# =============================================================================
# MySSH 卸载脚本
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

# 显示卸载后信息
show_post_uninstall_info() {
    echo ""
    success_msg "MySSH 卸载完成！"
    echo ""
    echo -e "${BLUE}已清理的内容:${NC}"
    echo "  🗑️  myssh程序文件"
    echo "  🗑️  SSH配置中的myssh配置块"
    echo "  🗑️  用户配置文件和目录"
    echo "  🗑️  shell配置中的PATH设置"
    echo ""
    echo -e "${YELLOW}重要提醒:${NC}"
    echo "  🔒 SSH密钥文件未被删除，仍然保留在 ~/.ssh/ 目录中"
    echo "  🔒 已创建的备份文件仍然保留，可以手动删除"
    echo "  🔄 如果您修改了其他配置文件引用myssh，请手动清理"
    echo ""
    echo -e "${BLUE}备份文件位置:${NC}"
    echo "  SSH配置备份: ~/.ssh/config.myssh_uninstall_backup"
    echo "  Shell配置备份: ~/.bashrc.myssh_uninstall_backup 等"
    echo ""
    echo -e "${GREEN}感谢使用 MySSH！${NC}"
    echo ""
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

# 主卸载流程
main() {
    echo -e "${BLUE}MySSH 卸载程序 v${MYSSH_VERSION}${NC}"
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

    # 显示卸载后信息
    show_post_uninstall_info
}

# 脚本入口
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi