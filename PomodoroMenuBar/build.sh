#!/bin/bash
set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
APP_NAME="番茄钟"
EXEC_NAME="PomodoroMenuBar"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"

echo "🔨 编译 $APP_NAME..."

# 创建输出目录
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# 编译 Swift 源文件
swiftc \
    -o "$BUILD_DIR/$EXEC_NAME" \
    "$PROJECT_DIR/Sources/"*.swift \
    -framework SwiftUI \
    -framework AppKit \
    -parse-as-library \
    -target "$(uname -m)-apple-macosx13.0" \
    -Osize

echo "📦 创建 .app bundle..."

# 创建 bundle 目录结构
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# 复制可执行文件
cp "$BUILD_DIR/$EXEC_NAME" "$APP_BUNDLE/Contents/MacOS/"

# 复制 Info.plist
cp "$PROJECT_DIR/Resources/Info.plist" "$APP_BUNDLE/Contents/"

# 清理中间文件
rm "$BUILD_DIR/$EXEC_NAME"

echo ""
echo "✅ 构建成功！"
echo ""
echo "📍 应用位置: $APP_BUNDLE"
echo ""
echo "🚀 启动方式："
echo "   open \"$APP_BUNDLE\""
echo ""
echo "💡 提示："
echo "   - 首次运行请在系统设置 → 隐私与安全性中允许运行"
echo "   - 应用会出现在菜单栏右侧，点击时钟图标展开"
echo "   - 使用 Cmd+, 打开设置，自定义各阶段时长"
echo ""
