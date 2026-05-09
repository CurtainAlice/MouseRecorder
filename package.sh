#!/bin/bash
set -e

APP_NAME="MouseRecorder"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUTPUT_DIR="$SCRIPT_DIR"
APP_BUNDLE="$OUTPUT_DIR/$APP_NAME.app"
BUILD_DIR="$SCRIPT_DIR/.build/release"

echo "🔨 Step 1: 编译项目..."
cd "$SCRIPT_DIR"
swift build -c release 2>&1

if [ ! -f "$BUILD_DIR/$APP_NAME" ]; then
    echo "❌ 编译失败"
    exit 1
fi
echo "   ✅ 编译完成"

echo ""
echo "🎨 Step 2: 生成应用图标..."

# 生成 1024x1024 图标
swift "$SCRIPT_DIR/generate_icon.swift" "/tmp/mouse_recorder_icon_1024.png"

# 创建 iconset 目录
ICONSET_DIR="/tmp/$APP_NAME.iconset"
rm -rf "$ICONSET_DIR"
mkdir -p "$ICONSET_DIR"

# 使用 sips 生成各种尺寸
SRC="/tmp/mouse_recorder_icon_1024.png"

sips -z 16 16 "$SRC" --out "$ICONSET_DIR/icon_16x16.png" > /dev/null 2>&1
sips -z 32 32 "$SRC" --out "$ICONSET_DIR/icon_16x16@2x.png" > /dev/null 2>&1
sips -z 32 32 "$SRC" --out "$ICONSET_DIR/icon_32x32.png" > /dev/null 2>&1
sips -z 64 64 "$SRC" --out "$ICONSET_DIR/icon_32x32@2x.png" > /dev/null 2>&1
sips -z 128 128 "$SRC" --out "$ICONSET_DIR/icon_128x128.png" > /dev/null 2>&1
sips -z 256 256 "$SRC" --out "$ICONSET_DIR/icon_128x128@2x.png" > /dev/null 2>&1
sips -z 256 256 "$SRC" --out "$ICONSET_DIR/icon_256x256.png" > /dev/null 2>&1
sips -z 512 512 "$SRC" --out "$ICONSET_DIR/icon_256x256@2x.png" > /dev/null 2>&1
sips -z 512 512 "$SRC" --out "$ICONSET_DIR/icon_512x512.png" > /dev/null 2>&1
sips -z 1024 1024 "$SRC" --out "$ICONSET_DIR/icon_512x512@2x.png" > /dev/null 2>&1

# 转换为 .icns
iconutil -c icns "$ICONSET_DIR" -o "$OUTPUT_DIR/AppIcon.icns"
rm -rf "$ICONSET_DIR"
echo "   ✅ 图标生成完成"

echo ""
echo "📦 Step 3: 创建 .app 应用包..."

# 清理旧的 .app
rm -rf "$APP_BUNDLE"

# 创建目录结构
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# 复制二进制文件
cp "$BUILD_DIR/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
chmod +x "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

# 复制图标
cp "$OUTPUT_DIR/AppIcon.icns" "$APP_BUNDLE/Contents/Resources/AppIcon.icns"

# 创建 Info.plist
cat > "$APP_BUNDLE/Contents/Info.plist" << 'PLIST_EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>MouseRecorder</string>
    <key>CFBundleDisplayName</key>
    <string>MouseRecorder</string>
    <key>CFBundleIdentifier</key>
    <string>com.leyin.MouseRecorder</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleExecutable</key>
    <string>MouseRecorder</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIconName</key>
    <string>AppIcon</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <false/>
</dict>
</plist>
PLIST_EOF

echo "   ✅ .app 应用包创建完成"

echo ""
echo "=========================================="
echo "✅ 打包完成！"
echo "=========================================="
echo ""
echo "📍 应用位置: $APP_BUNDLE"
echo "📦 应用大小: $(du -sh "$APP_BUNDLE" | cut -f1)"
echo ""
echo "🚀 启动方式:"
echo "   open \"$APP_BUNDLE\""
echo ""
echo "⚠️  首次运行需要授予辅助功能权限："
echo "   系统设置 > 隐私与安全性 > 辅助功能 > 添加 MouseRecorder"
echo ""
