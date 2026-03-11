#!/bin/bash

# weapp-dev-workflow 安装脚本
# 用法:
#   install.sh --global           安装到全局 (~/.config/opencode/skills/)
#   install.sh --local <项目目录> 安装到指定项目 (.opencode/skills/)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$SCRIPT_DIR/skills"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

echo_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

echo_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

install_global() {
    echo_info "开始全局安装..."
    
    TARGET_DIR="$HOME/.config/opencode/skills"
    
    # 创建目标目录
    mkdir -p "$TARGET_DIR"
    
    # 检查 skills 目录
    if [ ! -d "$SKILLS_DIR" ]; then
        echo_error "skills 目录不存在: $SKILLS_DIR"
        exit 1
    fi
    
    # 创建符号链接
    for skill in "$SKILLS_DIR"/*/; do
        if [ -d "$skill" ]; then
            skill_name=$(basename "$skill")
            link_path="$TARGET_DIR/$skill_name"
            
            # 如果已存在，先删除
            if [ -L "$link_path" ] || [ -d "$link_path" ]; then
                rm -rf "$link_path"
            fi
            
            ln -s "$skill" "$link_path"
            echo_info "已安装: $skill_name"
        fi
    done
    
    echo_info "全局安装完成！"
    echo_info "安装位置: $TARGET_DIR"
}

install_local() {
    PROJECT_ROOT=$1
    
    # 检查项目目录
    if [ -z "$PROJECT_ROOT" ]; then
        echo_error "请指定项目目录"
        echo "用法: install.sh --local /path/to/project"
        exit 1
    fi
    
    # 转换为绝对路径
    PROJECT_ROOT=$(cd "$PROJECT_ROOT" && pwd)
    
    echo_info "开始项目本地安装..."
    echo_info "项目目录: $PROJECT_ROOT"
    
    TARGET_DIR="$PROJECT_ROOT/.opencode/skills"
    
    # 创建目标目录
    mkdir -p "$TARGET_DIR"
    
    # 检查 skills 目录
    if [ ! -d "$SKILLS_DIR" ]; then
        echo_error "skills 目录不存在: $SKILLS_DIR"
        exit 1
    fi
    
    # 创建符号链接
    for skill in "$SKILLS_DIR"/*/; do
        if [ -d "$skill" ]; then
            skill_name=$(basename "$skill")
            link_path="$TARGET_DIR/$skill_name"
            
            # 如果已存在，先删除
            if [ -L "$link_path" ] || [ -d "$link_path" ]; then
                rm -rf "$link_path"
            fi
            
            ln -s "$skill" "$link_path"
            echo_info "已安装: $skill_name"
        fi
    done
    
    echo_info "项目本地安装完成！"
    echo_info "安装位置: $TARGET_DIR"
    echo_info ""
    echo_info "注意: 项目本地的技能会覆盖全局技能"
}

# 主逻辑
case "$1" in
    --global)
        install_global
        ;;
    --local)
        install_local "$2"
        ;;
    *)
        echo "weapp-dev-workflow 安装脚本"
        echo ""
        echo "用法:"
        echo "  install.sh --global           安装到全局 (~/.config/opencode/skills/)"
        echo "  install.sh --local <项目目录> 安装到指定项目 (.opencode/skills/)"
        echo ""
        echo "示例:"
        echo "  ~/.weapp-workflow/install.sh --global"
        echo "  ~/.weapp-workflow/install.sh --local /path/to/my-project"
        exit 1
        ;;
esac
