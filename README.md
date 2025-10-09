# MySSH

MySSH 是一个 SSH 配置管理工具，完全兼容原生 SSH 命令，同时提供便捷的别名管理功能。支持自动更新，能够从 GitHub 仓库检查并自我更新到最新版本。

## 项目结构

```
myssh/
├── src/                    # 源代码目录
│   └── myssh              # 主程序 (v0.1.2)
├── doc/                   # 用户文档目录
│   └── UPDATE.md          # 更新日志
├── dev-doc/               # 开发文档目录（按版本管理）
├── tb/                    # 测试目录（按版本管理）
├── setup.sh               # 安装脚本
├── CLAUDE.md              # 项目指导文档
└── README.md              # 项目说明（本文件）
```

## 快速开始

### 安装

```bash
# 用户级安装（推荐）
./setup.sh install

# 系统级安装（需要 sudo）
./setup.sh install system
```

### 基本使用

```bash
# 添加新的 SSH 配置
myssh --add

# 查看所有配置
myssh --list

# 使用别名连接
myssh <别名>

# 完全兼容 SSH 命令
myssh user@hostname
myssh -p 2222 user@hostname

# 更新程序 (v0.1.2 新功能)
myssh --update

# 检查更新
myssh --update --check

# 查看版本信息
myssh --version
```

## 版本信息

### 当前版本: v0.1.2 (2025-10-10)

#### 🆕 v0.1.2 新功能
- **自动更新**: 支持从 GitHub 仓库自动检查并更新程序
- **备份回滚**: 更新前自动备份，失败时自动回滚
- **版本管理**: 智能的版本比较和缓存机制
- **安全更新**: 仅从官方仓库下载，确保安全性
- **用户友好**: 清晰的更新进度和状态提示

#### 命令参考
```bash
# 更新相关命令 (v0.1.2+)
myssh --update                    # 检查并执行更新
myssh --update --check            # 仅检查版本
myssh --update --force            # 强制更新
myssh --update --help             # 查看更新帮助

# 系统命令
myssh --version                   # 显示版本信息
myssh --help                      # 显示帮助信息
myssh --test                      # 运行系统自检
```

#### 更新示例
```bash
$ myssh --update
正在检查 MySSH 程序更新...
本地版本: v0.1.0
远程版本: v0.1.2
发现新版本: v0.1.2
是否要更新? [Y/n]: y
正在下载更新...
正在备份当前版本...
正在安装新版本...
MySSH 更新完成!
新版本: v0.1.2
```

## 文档位置

- **项目说明**: 本文件提供项目概览和快速开始指南
- **更新日志**: `doc/UPDATE.md` - 版本更新信息
- **开发文档**: `dev-doc/<version>/` - 按版本管理的技术设计和需求文档
- **测试文档**: `tb/<version>/` - 按版本管理的测试计划和报告

## 系统要求

### 运行环境
- **操作系统**: macOS, Linux
- **Shell**: Bash 4.0+
- **网络**: 更新功能需要互联网连接
- **依赖**: OpenSSH 客户端, curl 或 wget (用于更新功能)

### 权限要求
- **用户级安装**: 无需特殊权限
- **系统级安装**: 需要 sudo 权限
- **更新操作**: 需要对 myssh 程序文件的写权限

## 故障排除

### 常见问题

#### 更新相关问题
```bash
# 网络连接问题
$ myssh --update
网络连接不可用，无法检查更新
# 解决方案: 检查网络连接或使用代理

# 权限问题
$ myssh --update
权限不足，无法更新程序
# 解决方案: 使用 sudo 或检查文件权限

# 回滚操作
# 如果更新失败，程序会自动回滚
# 手动回滚可以查看 ~/.myssh_backups/ 目录
```

#### 配置相关问题
```bash
# 查看配置状态
myssh --list

# 运行系统自检
myssh --test

# 查看详细错误信息
myssh --help
```

## 开发和测试

### 运行测试
```bash
# 进入测试目录
cd tb/0.1.2/

# 运行所有测试
./run_all_tests.sh

# 运行单元测试
./run_unit_tests.sh

# 运行集成测试
./run_integration_tests.sh
```

### 查看测试结果
测试结果保存在 `tb/0.1.2/test_results/` 目录中，包含详细的测试日志和报告。

## 支持

如有问题或建议，请：
1. 查看本文件的快速开始部分
2. 查看 `doc/UPDATE.md` 了解最新更新信息
3. 运行 `myssh --test` 进行系统自检
4. 查看 `dev-doc/0.1.2/` 目录下的技术文档获取详细信息

## 版权信息

- **当前版本**: v0.1.2
- **发布日期**: 2025年10月10日
- **项目仓库**: https://github.com/Ruan-PKU/MySSH
- **文档更新**: 详见 `doc/UPDATE.md` 更新日志