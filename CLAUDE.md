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
# 运行内置自检测试（推荐）
myssh --test

# 测试安装状态和配置
./setup.sh status

# 验证 SSH 配置语法
ssh -F ~/.ssh/config -T hostname

# 测试特定功能模块
bash -c 'source src/myssh && init_config_env && list_configs'
```

### 调试和开发
```bash
# 检查配置文件权限和内容
ls -la ~/.ssh/config
ls -la ~/Library/Application\ Support/myssh/config  # macOS
ls -la ~/.config/myssh/config                       # Linux

# 使用详细模式调试 SSH 连接
myssh -v user@hostname
myssh -vvv user@hostname

# 测试 SSH 参数转发功能
myssh -G user@hostname

# 验证跨平台兼容性
bash -c 'source src/myssh && detect_os'
bash -c 'source src/myssh && get_config_dir'
```

## 代码架构

### 核心文件结构
- `src/myssh` - 主程序脚本（834行），包含所有核心功能
- `setup.sh` - 安装和配置脚本（根目录，810行）
- `doc/README.md` - 用户文档和使用指南
- `doc/UPDATE.md` - 更新日志和发布说明
- `dev-doc/` - 开发文档目录（按版本管理）
- `tb/` - 测试文档目录（按版本管理）
- `CLAUDE.md` - 项目指导文档（根目录）

### 主要模块
1. **命令路由模块** (`src/myssh:272-284`) - 智能判断 myssh 特定命令和 SSH 命令
2. **配置管理模块** (`src/myssh:366-633`) - 处理配置的增删查改，支持双重存储
3. **SSH 转发模块** (`src/myssh:640-665`) - 完全透明转发到原生 SSH 客户端
4. **跨平台兼容模块** (`src/myssh:49-149`) - 自动检测并处理 macOS/Linux 差异
5. **安全验证模块** (`src/myssh:155-230`) - 输入验证、权限控制和错误处理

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
- **权限控制**: 配置文件权限设置为 600，目录权限设置为 700
- **敏感信息保护**: 不存储密码信息，仅保存连接参数
- **输入验证**: 使用 `sanitize_input()` 函数进行严格的输入验证和参数清理
- **原子性更新**: 配置文件更新时创建备份，确保操作原子性
- **安全备份**: 卸载时自动创建配置备份，防止意外数据丢失

### 错误处理
- 使用标准错误码 (E_SUCCESS=0, E_INVALID_ARGS=1, 等)
- 提供友好的错误提示信息
- 优雅处理文件权限和不存在的情况

### 配置文件格式
- **自定义格式**: `别名|用户名|主机地址|端口|密钥文件|创建时间|最后使用时间`
- **SSH 配置块**: 标准 `~/.ssh/config` 格式，带 `# myssh:` 注释标记，便于管理

### 核心算法设计
- **智能路由**: `is_myssh_command()` 函数自动识别命令类型
- **跨平台适配**: `detect_os()` + `safe_sed()` 组合处理系统差异
- **双重存储**: 同时维护自定义配置和标准SSH配置，确保兼容性
- **安全验证**: 多层输入验证 + 权限控制，防止配置注入攻击

## 关键实现细节

### 智能命令路由算法
项目核心在于 `is_myssh_command()` 函数的智能路由机制：
- **myssh 命令**: `--add`, `--list`, `--remove`, `--help`, `--version`, `--test`
- **SSH 命令**: 其他所有参数，包括标准 SSH 选项和连接参数
- **别名识别**: 通过 `is_saved_alias()` 检查是否为保存的配置别名

### 双重配置存储机制
1. **自定义格式**: 便于程序读取和写入，字段用 `|` 分隔
2. **SSH 配置块**: 标准格式，便于原生 SSH 客户端使用
3. **同步更新**: 添加/删除配置时同时更新两个文件
4. **冲突处理**: 卸载时自动清理 SSH 配置中的 myssh 配置块

### 跨平台适配策略
- **路径检测**: `detect_os()` + `get_config_dir()` 自动选择合适路径
- **命令兼容**: `safe_sed()` 处理 macOS 和 Linux 的 sed 命令差异
- **文件操作**: `safe_mktemp()` 提供跨平台的临时文件创建

## 项目特色

这个项目的核心价值在于：
1. **智能命令路由** - 自动判断是 myssh 命令还是 SSH 命令
2. **双重配置存储** - 自定义格式 + 标准 SSH 配置，确保完全兼容
3. **完全透明转发** - 所有 SSH 参数无损转发到原生 SSH
4. **用户友好** - 简化的别名管理，完整的 SSH 功能保持
5. **安全可靠** - 严格的权限控制和输入验证机制

在开发时需要保持这些核心特性的完整性。

## 版本管理

### 当前版本信息
- **版本号**: 0.1.0
- **发布日期**: 2025-10-09
- **代码规模**: 主程序 834 行，安装脚本 810 行
- **支持平台**: macOS, Linux

### 版本发布流程
1. **代码审查**: 确保所有模块功能正常，测试通过
2. **文档更新**: 更新 `doc/UPDATE.md` 和版本相关文档
3. **版本标记**: 更新 `src/myssh` 和 `setup.sh` 中的版本号
4. **测试验证**: 运行 `myssh --test` 确保自检通过
5. **安装测试**: 验证用户级和系统级安装流程

### 开发规范
- **模块化设计**: 新功能应保持模块独立性
- **向后兼容**: 配置文件格式变更需要考虑升级路径
- **跨平台优先**: 所有新功能必须支持 macOS 和 Linux
- **安全第一**: 任何涉及配置文件的修改都需要考虑安全影响
- 测试文件都生成到对应的tb版本号文件夹中