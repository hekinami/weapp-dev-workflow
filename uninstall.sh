#!/bin/bash

# weapp-dev-workflow 卸载脚本
# 用法:
#   uninstall.sh --global           卸载全局安装
#   uninstall.sh --local <项目目录> 卸载项目本地安装

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

echo_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

uninstall_global() {
    echo_info "开始卸载全局安装..."
    
    TARGET_DIR="$HOME/.config/opencode/skills"
    
    if [ ! -d "$TARGET_DIR" ]; then
        echo_info "目标目录不存在，无需卸载: $TARGET_DIR"
        exit 0
    fi
    
    # 删除 weapp-* 符号链接
    count=0
    for link in "$TARGET_DIR"/weapp-*; do
        if [ -L "$link" ]; then
            rm -f "$link"
            echo_info "已卸载: $(basename "$link")"
            count=$((count + 1))
        fi
    done
    
    if [ $count -eq 0 ]; then
        echo_info "未找到已安装的 weapp-dev-workflow 技能"
    else
        echo_info "全局卸载完成！共卸载 $count 个技能"
    fi
}

uninstall_local() {
    PROJECT_ROOT=$1
    
    if [ -z "$PROJECT_ROOT" ]; then
        echo_error "请指定项目目录"
        echo "用法: uninstall.sh --local /path/to/project"
        exit 1
    fi
    
    # 转换为绝对路径
    PROJECT_ROOT=$(cd "$PROJECT_ROOT" && pwd)
    
    echo_info "开始卸载项目本地安装..."
    echo_info "项目目录: $PROJECT_ROOT"
    
    TARGET_DIR="$PROJECT_ROOT/.opencode/skills"
    
    if [ ! -d "$TARGET_DIR" ]; then
        echo_info "目标目录不存在，无需卸载: $TARGET_DIR"
        exit 0
    fi
    
    # 删除 weapp-* 符号链接
    count=0
    for link in "$TARGET_DIR"/weapp-*; do
        if [ -L "$link" ]; then
            rm -f "$link"
            echo_info "已卸载: $(basename "$link")"
            count=$((count + 1))
        fi
    done
    
    if [ $count -eq 0 ]; then
        echo_info "未找到已安装的 weapp-dev-workflow 技能"
    else
        echo_info "项目本地卸载完成！共卸载 $count 个技能"
    fi
}

# 主逻辑
case "$1" in
    --global)
        uninstall_global
        ;;
    --local)
        uninstall_local "$2"
        ;;
    *)
        echo "weapp-dev-workflow 卸载脚本"
        echo ""
        echo "用法:"
        echo "  uninstall.sh --global           卸载全局安装"
        echo "  uninstall.sh --local <项目目录> 卸载项目本地安装"
        echo ""
        echo "示例:"
        echo "  ~/.weapp-workflow/uninstall.sh --global"
        echo "  ~/.weapp-workflow/uninstall.sh --local /path/to/my-project"
        exit 1
        ;;
esac
