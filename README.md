# MySSH

MySSH 是一个 SSH 配置管理工具，完全兼容原生 SSH 命令，同时提供便捷的别名管理功能。

## 项目结构

```
myssh/
├── src/                    # 源代码目录
│   └── myssh              # 主程序
├── doc/                   # 用户文档目录
│   └── UPDATE.md          # 更新日志
├── dev-doc/               # 开发文档目录（按版本管理）
│   └── 0.1.0/
│       ├── myssh技术设计文档.md
│       └── myssh需求文档.md
├── tb/                    # 测试目录（按版本管理）
│   └── 0.1.0/
│       ├── 测试计划.md
│       └── 测试报告.md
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
```

## 文档位置

- **项目说明**: 本文件提供项目概览和快速开始指南
- **更新日志**: `doc/UPDATE.md` - 版本更新信息
- **开发文档**: `dev-doc/<version>/` - 按版本管理的技术设计和需求文档
- **测试文档**: `tb/<version>/` - 按版本管理的测试计划和报告

## 支持

如有问题或建议，请查看本文件的快速开始部分或查看 `doc/UPDATE.md` 了解最新更新。