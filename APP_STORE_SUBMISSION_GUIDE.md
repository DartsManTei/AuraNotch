# AuraNotch · Mac App Store 上架操作指南与合规白皮书

本项目已完全按照 **Apple App Store Review Guidelines** 与 **macOS App Sandbox** 标准完成架构合规重构，具备提交 Mac App Store 的全部技术资质。

---

## 一、 项目合规配置现状

| 检查项 | 状态 | 配置文件与实现路径 |
| :--- | :---: | :--- |
| **强制应用沙盒 (App Sandbox)** | ✅ **已启用** | `Resources/AuraNotch.entitlements` |
| **网络请求权限** | ✅ **已配置** | `com.apple.security.network.client`（天气、歌词、AI 对话） |
| **摄像头访问声明** | ✅ **已配置** | `com.apple.security.device.camera` + `NSCameraUsageDescription` |
| **拖拽文件访问** | ✅ **已配置** | `com.apple.security.files.user-selected.read-write` |
| **音乐播放器联动** | ✅ **已配置** | `scripting-targets` + `com.apple.Music` & `com.spotify.client` |
| **原生 ZIP 归档引擎** | ✅ **已重构** | 采用系统原生 `NSFileCoordinator` 沙盒压缩，彻底移除外部子进程 |
| **Apple 隐私清单** | ✅ **已内置** | `Resources/PrivacyInfo.xcprivacy`（通过 2024+ 自动合规审查） |
| **Retina 应用图标** | ✅ **已内置** | 16px ~ 1024px @2x 完整 `AppIcon.icns` |

---

## 二、 App Store Connect 创建与基本信息

登录 [Apple Developer Portal](https://developer.apple.com/account/) 与 [App Store Connect](https://appstoreconnect.apple.com/)：

1. **注册 Bundle ID (App IDs)**：
   - **Description**: `AuraNotch`
   - **Bundle ID (Explicit)**: `com.auranotch.notchisland`
   - **Capabilities**: 勾选 `App Sandbox`
2. **新建 macOS App**：
   - **名称**：`AuraNotch · 流光岛` (如名称被占用可使用 `AuraNotch - 效率岛与心流番茄钟`)
   - **主语言**：简体中文 (`zh-Hans`)
   - **SKU**：`auranotch_mac_01`
   - **主要类别**：效率 (`Productivity`)
   - **次要类别**：实用工具 (`Utilities`)

---

## 三、 审核备注模板 (App Review Information) ⭐️⭐️⭐️

> 💡 **Apple 审核团队对于调用摄像头和 AppleScript 的应用会人工审核其必要性。提交时请直接将以下文字复制到 App Store Connect 的「审核备注 (Review Notes)」文本框中：**

```text
Dear Apple Review Team,

AuraNotch is a native macOS productivity suite designed for the MacBook Notch and Menu Bar. Below is the justification for the entitlements requested in this submission:

1. Camera Entitlement (com.apple.security.device.camera):
AuraNotch includes a built-in "Compact Beauty Mirror" (随身美妆镜) feature inside the Dynamic Island. When users hover or expand the notch and click the camera icon, it displays a low-latency local mirror preview using standard AVFoundation AVCaptureSession. AuraNotch NEVER records, saves, processes, or uploads any video or photos. All frames remain local in memory.

2. AppleScript / Scripting Targets (com.apple.Music & com.spotify.client):
AuraNotch provides a dynamic music ticker and real-time synchronized lyrics on the notch wings. It queries the track title, artist name, and player position from Apple Music or Spotify via standard Apple Events, and allows users to play/pause or skip tracks without leaving their current workflow.

3. File Access & Archiving:
The "File Shelf" (文件暂存箱) operates strictly on user-selected or drag-and-dropped files using Apple's native NSFileCoordinator archiving. No unauthorized file access occurs.

4. AI Assistant Feature:
The AI brain is purely client-driven and allows users to input their own standard API keys. Conversations can be cleared locally at any time.

Thank you for your time and assistance in reviewing our application!
```

---

## 四、 本地一键打包与正式上传流程

### 步骤 1：本地校验打包 (Dry-Run)
在终端运行：
```bash
cd /Users/00555733/.gemini/antigravity/scratch/AuraNotch
./Scripts/package_for_app_store.sh
```
执行后将在 `build/` 目录下生成沙盒校验版 `AuraNotch-AppStore.pkg`。

### 步骤 2：使用 Apple 开发者证书进行正式签名（有证书时）
拥有 Apple 开发者账号后，在终端执行带有证书名称的签名打包：
```bash
./Scripts/package_for_app_store.sh "Apple Distribution: 你的名字/公司名 (TeamID)" "3rd Party Mac Developer Installer: 你的名字/公司名 (TeamID)"
```

### 步骤 3：上传至 App Store Connect
在 Mac App Store 下载安装 Apple 官方免费工具 **Transporter**：
1. 打开 **Transporter.app**，登录你的 Apple ID；
2. 将生成的 `build/AuraNotch-AppStore.pkg` 拖入 Transporter 窗口；
3. 点击 **交付 (Deliver)**，系统将在 1~2 分钟内校验并自动上传至 App Store Connect；
4. 登录 App Store Connect 选择构建版本，保存并提交审核！
