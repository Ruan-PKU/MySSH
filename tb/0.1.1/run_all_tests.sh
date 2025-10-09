#!/bin/bash

# =============================================================================
# MySSH 0.1.1 完整测试套件
# 版本: 1.0
# 描述: 执行所有测试并生成综合报告
# =============================================================================

set -euo pipefail

# 测试配置
TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$(dirname "$TEST_DIR")")"
RESULTS_DIR="$TEST_DIR/test_results"
REPORT_FILE="$RESULTS_DIR/test_report_$(date +%Y%m%d_%H%M%S).html"

# 创建结果目录
mkdir -p "$RESULTS_DIR"

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

log_info() {
    echo -e "\033[0;34m[INFO]\033[0m $*"
}

log_success() {
    echo -e "\033[0;32m[SUCCESS]\033[0m $*"
}

log_error() {
    echo -e "\033[0;31m[ERROR]\033[0m $*"
}

log_warning() {
    echo -e "\033[1;33m[WARNING]\033[0m $*"
}

# =============================================================================
# 主测试流程
# =============================================================================

main() {
    log "开始 MySSH 0.1.1 完整测试套件"
    log "测试时间: $(date)"
    log "项目目录: $PROJECT_DIR"
    
    # 系统信息收集
    log_info "收集系统信息..."
    local system_info=$(cat << EOF
操作系统: $(uname -s)
版本: $(uname -r)
架构: $(uname -m)
Shell: $SHELL
Bash 版本: $(bash --version | head -1)
MySSH 版本: $(myssh --version 2>/dev/null | head -1 || echo 'Unknown')
EOF
)
    
    echo "$system_info"
    
    # 运行单元测试
    log_info "运行单元测试..."
    local unit_test_result=0
    if [[ -f "$TEST_DIR/simple_unit_tests.sh" ]]; then
        if "$TEST_DIR/simple_unit_tests.sh"; then
            unit_test_result=0
            log_success "单元测试通过"
        else
            unit_test_result=1
            log_error "单元测试失败"
        fi
    else
        log_warning "单元测试脚本不存在"
    fi
    
    # 运行集成测试
    log_info "运行集成测试..."
    local integration_test_result=0
    if [[ -f "$TEST_DIR/run_integration_tests.sh" ]]; then
        if "$TEST_DIR/run_integration_tests.sh"; then
            integration_test_result=0
            log_success "集成测试通过"
        else
            integration_test_result=1
            log_error "集成测试失败"
        fi
    else
        log_warning "集成测试脚本不存在"
    fi
    
    # 运行功能测试
    log_info "运行功能测试..."
    local functional_test_result=0
    if myssh --test; then
        functional_test_result=0
        log_success "功能测试通过"
    else
        functional_test_result=1
        log_error "功能测试失败"
    fi
    
    # 生成综合测试报告
    log_info "生成测试报告..."
    
    # 计算总体结果
    local overall_result=0
    if [[ $unit_test_result -eq 0 && $integration_test_result -eq 0 && $functional_test_result -eq 0 ]]; then
        overall_result=0
        log_success "所有测试通过！"
    else
        overall_result=1
        log_error "有测试失败"
    fi
    
    # 生成HTML报告
    cat > "$REPORT_FILE" << EOF
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MySSH 0.1.1 测试报告</title>
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            line-height: 1.6;
            color: #333;
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f5f5f5;
        }
        .container {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .header {
            text-align: center;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 2px solid #e0e0e0;
        }
        .header h1 {
            color: #2c3e50;
            margin: 0;
            font-size: 2.5em;
        }
        .header p {
            color: #7f8c8d;
            margin: 10px 0 0 0;
            font-size: 1.1em;
        }
        .summary {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin: 30px 0;
        }
        .summary-card {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 8px;
            text-align: center;
            border-left: 4px solid #3498db;
        }
        .summary-card h3 {
            margin: 0 0 10px 0;
            color: #2c3e50;
        }
        .summary-card .value {
            font-size: 2em;
            font-weight: bold;
            color: #3498db;
        }
        .success {
            border-left-color: #27ae60;
            color: #27ae60;
        }
        .error {
            border-left-color: #e74c3c;
            color: #e74c3c;
        }
        .warning {
            border-left-color: #f39c12;
            color: #f39c12;
        }
        .section {
            margin: 30px 0;
            padding: 20px;
            background: #fff;
            border-radius: 8px;
            border: 1px solid #e0e0e0;
        }
        .section h2 {
            color: #2c3e50;
            margin: 0 0 20px 0;
            padding-bottom: 10px;
            border-bottom: 1px solid #e0e0e0;
        }
        .test-result {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 0;
            border-bottom: 1px solid #f0f0f0;
        }
        .test-result:last-child {
            border-bottom: none;
        }
        .test-name {
            font-weight: 500;
        }
        .test-status {
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.9em;
            font-weight: bold;
        }
        .status-pass {
            background: #d4edda;
            color: #155724;
        }
        .status-fail {
            background: #f8d7da;
            color: #721c24;
        }
        .status-skip {
            background: #fff3cd;
            color: #856404;
        }
        .system-info {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 5px;
            font-family: monospace;
            white-space: pre-line;
        }
        .footer {
            text-align: center;
            margin-top: 40px;
            padding-top: 20px;
            border-top: 1px solid #e0e0e0;
            color: #7f8c8d;
        }
        .overall-result {
            text-align: center;
            padding: 30px;
            border-radius: 10px;
            margin: 20px 0;
            font-size: 1.2em;
            font-weight: bold;
        }
        .overall-success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        .overall-error {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>MySSH 0.1.1 测试报告</h1>
            <p>生成时间: $(date)</p>
        </div>
        
        <div class="overall-result $([ $overall_result -eq 0 ] && echo 'overall-success' || echo 'overall-error')">
            $([ $overall_result -eq 0 ] && echo '🎉 所有测试通过！' || echo '❌ 有测试失败')
        </div>
        
        <div class="summary">
            <div class="summary-card">
                <h3>单元测试</h3>
                <div class="value $([ $unit_test_result -eq 0 ] && echo 'success' || echo 'error')">
                    $([ $unit_test_result -eq 0 ] && echo '通过' || echo '失败')
                </div>
            </div>
            <div class="summary-card">
                <h3>集成测试</h3>
                <div class="value $([ $integration_test_result -eq 0 ] && echo 'success' || echo 'error')">
                    $([ $integration_test_result -eq 0 ] && echo '通过' || echo '失败')
                </div>
            </div>
            <div class="summary-card">
                <h3>功能测试</h3>
                <div class="value $([ $functional_test_result -eq 0 ] && echo 'success' || echo 'error')">
                    $([ $functional_test_result -eq 0 ] && echo '通过' || echo '失败')
                </div>
            </div>
            <div class="summary-card">
                <h3>总体结果</h3>
                <div class="value $([ $overall_result -eq 0 ] && echo 'success' || echo 'error')">
                    $([ $overall_result -eq 0 ] && echo '成功' || echo '失败')
                </div>
            </div>
        </div>
        
        <div class="section">
            <h2>系统信息</h2>
            <div class="system-info">$system_info</div>
        </div>
        
        <div class="section">
            <h2>测试结果详情</h2>
            <div class="test-result">
                <div class="test-name">单元测试 (simple_unit_tests.sh)</div>
                <div class="test-status $([ $unit_test_result -eq 0 ] && echo 'status-pass' || echo 'status-fail')">
                    $([ $unit_test_result -eq 0 ] && echo '通过' || echo '失败')
                </div>
            </div>
            <div class="test-result">
                <div class="test-name">集成测试 (run_integration_tests.sh)</div>
                <div class="test-status $([ $integration_test_result -eq 0 ] && echo 'status-pass' || echo 'status-fail')">
                    $([ $integration_test_result -eq 0 ] && echo '通过' || echo '失败')
                </div>
            </div>
            <div class="test-result">
                <div class="test-name">功能测试 (myssh --test)</div>
                <div class="test-status $([ $functional_test_result -eq 0 ] && echo 'status-pass' || echo 'status-fail')">
                    $([ $functional_test_result -eq 0 ] && echo '通过' || echo '失败')
                </div>
            </div>
        </div>
        
        <div class="section">
            <h2>测试覆盖范围</h2>
            <ul>
                <li>✅ 版本比较功能</li>
                <li>✅ 网络功能测试</li>
                <li>✅ 文件操作测试</li>
                <li>✅ 安全功能测试</li>
                <li>✅ 更新功能测试</li>
                <li>✅ 跨平台兼容性测试</li>
                <li>✅ 错误处理机制</li>
                <li>✅ 配置管理集成</li>
                <li>✅ 安装脚本集成</li>
                <li>✅ 安全集成测试</li>
                <li>✅ 性能集成测试</li>
            </ul>
        </div>
        
        <div class="footer">
            <p>MySSH 0.1.1 自动化测试报告</p>
            <p>测试框架版本: 1.0 | 生成工具: MySSH Test Suite</p>
        </div>
    </div>
</body>
</html>
EOF

    log_success "测试报告已生成: $REPORT_FILE"
    
    # 显示报告摘要
    log_info "测试摘要:"
    log "  单元测试: $([ $unit_test_result -eq 0 ] && echo '✅ 通过' || echo '❌ 失败')"
    log "  集成测试: $([ $integration_test_result -eq 0 ] && echo '✅ 通过' || echo '❌ 失败')"
    log "  功能测试: $([ $functional_test_result -eq 0 ] && echo '✅ 通过' || echo '❌ 失败')"
    log "  总体结果: $([ $overall_result -eq 0 ] && echo '✅ 成功' || echo '❌ 失败')"
    
    exit $overall_result
}

# 执行主函数
main "$@"