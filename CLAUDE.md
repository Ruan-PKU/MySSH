# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

MySSH 是一个 SSH 配置管理工具，完全兼容原生 SSH 命令，同时提供便捷的别名管理功能。它允许用户通过简单别名快速连接常用服务器，可以作为 SSH 命令的完整替代品。

## 常用命令

### 安装和设置
```bash
# 安装 myssh（用户级，默认）
./setup.sh install

# 系统级安装（需要 sudo）
./setup.sh install system

# 查看安装状态
./setup.sh status

# 卸载
./setup.sh uninstall
```

### myssh 核心功能
```bash
# 添加新的 SSH 配置
myssh --add

# 查看所有保存的配置
myssh --list

# 使用别名快速连接
myssh <别名>

# 删除配置
myssh --remove <别名>

# 查看帮助
myssh --help

# 运行自检测试
myssh --test
```

### SSH 完全兼容使用
所有标准 SSH 命令都完全支持：
```bash
# 基本连接
myssh user@hostname
myssh -p 2222 user@hostname
myssh -i ~/.ssh/key.pem user@hostname

# 端口转发
myssh -L 8080:localhost:80 user@hostname
myssh -R 2222:localhost:22 user@hostname
myssh -D 1080 user@hostname

# 执行远程命令
myssh user@hostname "ls -la"
myssh -t user@hostname "top"

# 高级选项
myssh -o "ForwardAgent=yes" user@hostname
myssh -X user@hostname
myssh -C user@hostname
```

## 开发和测试

### 测试命令
```bash
# 运行自检测试
myssh --test

# 测试安装脚本
./setup.sh status

# 验证 SSH 配置语法
ssh -F ~/.ssh/config -T hostname
```

### 调试和开发
```bash
# 检查配置文件权限
ls -la ~/.ssh/config
ls -la ~/Library/Application\ Support/myssh/config

# 使用详细模式调试 SSH 连接
myssh -v user@hostname
myssh -vvv user@hostname

# 测试 SSH 转发功能
myssh -G user@hostname
```

## 代码架构

### 核心文件结构
- `src/myssh` - 主程序脚本，包含所有核心功能
- `setup.sh` - 安装和配置脚本（根目录）
- `doc/README.md` - 用户文档和使用指南
- `doc/UPDATE.md` - 更新日志和发布说明
- `dev-doc/0.1.0/myssh技术设计文档.md` - 详细技术设计文档
- `dev-doc/0.1.0/myssh需求文档.md` - 产品需求文档
- `tb/0.1.0/` - 测试相关文件和生成的文档
- `CLAUDE.md` - 项目指导文档（根目录）

### 主要模块
1. **命令路由模块** - 区分 myssh 特定命令和 SSH 命令
2. **配置管理模块** - 处理配置的增删查改
3. **SSH 转发模块** - 无损转发到原生 SSH 客户端
4. **跨平台兼容模块** - 处理 macOS/Linux 差异

### 配置文件系统
- **自定义配置**: `~/Library/Application Support/myssh/config` (macOS) 或 `~/.config/myssh/config` (Linux)
- **SSH 配置**: `~/.ssh/config` (自动生成标准 SSH 配置块)

### 设计原则
- **完全兼容**: 支持所有 SSH 命令参数和功能
- **无侵入**: 不影响现有 SSH 配置和使用习惯
- **跨平台**: 支持 macOS 和 Linux 系统
- **安全可靠**: 配置文件权限控制，不存储敏感信息

## 开发注意事项

### 跨平台兼容性
- 使用 `detect_os()` 函数检测操作系统
- 使用 `safe_sed()` 函数处理不同系统的 sed 命令差异
- 路径处理使用系统特定的配置目录

### 安全考虑
- 配置文件权限设置为 600
- 不存储密码信息，仅保存连接参数
- 严格的输入验证和参数清理
- 原子性配置文件更新

### 错误处理
- 使用标准错误码 (E_SUCCESS=0, E_INVALID_ARGS=1, 等)
- 提供友好的错误提示信息
- 优雅处理文件权限和不存在的情况

### 配置文件格式
- 自定义格式：`别名|用户名|主机地址|端口|密钥文件|创建时间|最后使用时间`
- SSH 配置块格式：标准 `~/.ssh/config` 格式，带注释标记

## 项目特色

这个项目的核心价值在于：
1. **智能命令路由** - 自动判断是 myssh 命令还是 SSH 命令
2. **双重配置存储** - 自定义格式 + 标准 SSH 配置
3. **完全透明转发** - 所有 SSH 参数无损转发到原生 SSH
4. **用户友好** - 简化的别名管理，完整的 SSH 功能保持

在开发时需要保持这些核心特性的完整性。