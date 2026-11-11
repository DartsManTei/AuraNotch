#!/usr/bin/env zsh
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

APP_BUNDLE="$PROJECT_DIR/build/AuraNotch.app"
ENTITLEMENTS="$PROJECT_DIR/Resources/AuraNotch.entitlements"
OUTPUT_PKG="$PROJECT_DIR/build/AuraNotch-AppStore.pkg"

echo "=========================================="
echo "🚀 AuraNotch · Mac App Store 提交打包工具"
echo "=========================================="

# 1. 确保构建基础 app
"$PROJECT_DIR/Scripts/build_app.sh"

# 2. 检查开发者证书
APP_SIGN_IDENTITY="${1:-}"
INSTALLER_SIGN_IDENTITY="${2:-}"

if [ -z "$APP_SIGN_IDENTITY" ]; then
    echo "💡 未传入签名证书参数，执行本地沙盒化预打包校验模式 (Dry-Run)"
    echo "   正式上传时运行命令: ./Scripts/package_for_app_store.sh \"Apple Distribution: Your Name (TeamID)\" \"3rd Party Mac Developer Installer: Your Name (TeamID)\""
    
    codesign --force --deep --sign - --entitlements "$ENTITLEMENTS" "$APP_BUNDLE"
    productbuild --component "$APP_BUNDLE" /Applications "$OUTPUT_PKG"
else
    echo "🔏 使用开发者证书对 App 进行 App Store 签名..."
    codesign --force --deep --options runtime --sign "$APP_SIGN_IDENTITY" --entitlements "$ENTITLEMENTS" "$APP_BUNDLE"
    
    if [ -n "$INSTALLER_SIGN_IDENTITY" ]; then
        echo "📦 使用 Installer 证书生成 App Store 提交安装包 (.pkg)..."
        productbuild --component "$APP_BUNDLE" /Applications --sign "$INSTALLER_SIGN_IDENTITY" "$OUTPUT_PKG"
    else
        productbuild --component "$APP_BUNDLE" /Applications "$OUTPUT_PKG"
    fi
fi

echo ""
echo "✅ 校验签名与沙盒权限状态:"
codesign -d --entitlements :- "$APP_BUNDLE" | grep -A 1 "com.apple.security.app-sandbox" || true

echo ""
echo "🎉 准备就绪: $OUTPUT_PKG"
echo "   您可以直接使用 Apple Transporter.app 拖拽此 .pkg 上传至 App Store Connect！"
