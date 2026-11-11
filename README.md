# AuraNotch · 流光岛 🏝️

[![macOS 14.0+](https://img.shields.io/badge/macOS-14.0%2B-blue?logo=apple&style=flat-square)](https://apple.com/macos)
[![Swift 6](https://img.shields.io/badge/Swift-6.0-F05138?logo=swift&style=flat-square)](https://swift.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg?style=flat-square)](LICENSE)
[![Release](https://img.shields.io/badge/Release-v1.0.0-orange?style=flat-square)](https://github.com/wushaonan/AuraNotch/releases)

> **专为 MacBook 刘海屏与外接显示器打造的原生效率工作站**  
> 结合「灵动岛交互 + 心流番茄钟 + 实时歌词同步 + 极速暂存箱 + AI 灵动智脑」，极致原生，丝滑灵动。

---

## 📥 下载安装

可以直接从 [GitHub Releases](https://github.com/wushaonan/AuraNotch/releases/latest) 下载最新版本：

- 💿 **[下载 AuraNotch-v1.0.0.dmg](https://github.com/wushaonan/AuraNotch/releases/latest/download/AuraNotch-v1.0.0.dmg)** (推荐)
- 📦 **[下载 AuraNotch-v1.0.0-macOS.zip](https://github.com/wushaonan/AuraNotch/releases/latest/download/AuraNotch-v1.0.0-macOS.zip)**

> 💡 **首次打开提示「无法打开 / 未知开发者」？**  
> 因为本项目为开源免费发布，未加入每年 $99 的商业公证。遇到提示时：  
> **方式一**：在访达「应用程序」中，**按住 Control 键（或右键）点击 AuraNotch 图标**，选择 **「打开」** 并在弹窗中点 **「仍然打开」** 即可。  
> **方式二**：在终端运行：`xattr -cr /Applications/AuraNotch.app`

---

## ✨ 核心特性矩阵

### 1. 🏝️ 物理刘海硬件级避让 & 双翼对称布局
- **零遮挡设计**：针对 14" / 16" MacBook Pro 物理摄像头（约 188pt 硬件外框）建立绝对安全区，标签与操作栏完全位于硬件下方，双翼信息向外展开；
- **多种流光材质**：纯黑 OLED 隐身、macOS 原生液态玻璃（Liquid Glass）、冰晶毛玻璃、流光呼吸霓虹与透明 HUD。

### 2. 🍅 流光番茄钟 & 待办心流联动
- **双向联动**：一键锁定待办事项并开启 25 分钟倒计时；
- **视觉反馈**：锁定任务整行微光高亮，实时火焰倒计时徽标，状态自动流转为「进行中」；
- **灵动通告**：启动与完成时毫秒级弹出灵动岛顶部通知横幅并播放提示音。

### 3. 🎵 实时流光声域 & 歌词同步
- **播放源支持**：无缝读取 Apple Music & Spotify 实时播放状态；
- **LRCLIB 自动在线歌词**：自动检索逐句/逐字精准歌词，支持紧凑态刘海右翼滚动与桌面漂浮歌词弹幕；
- **内置环境白噪音**：夜雨霓虹、星际脉动、深海潮汐、暖冬书馆 4 款高保真合成声场。

### 4. 📋 灵感方舱 & 显式日期打卡日历
- **日历心流打卡**：支持日/周/月三视图，显式标注公历公历日期与专注热力分布；
- **临时灵感速记**：高对比度描边速记框，单点收纳调色盘，支持一键复制与大窗展开专注编辑。

### 5. 📦 文件暂存箱 & 极速转换
- 拖拽任意图片或文件至刘海快速暂存；
- 支持批量图片压缩转换（JPEG / PNG / TIFF）与原生 `NSFileCoordinator` 沙盒 ZIP 归档。

### 6. 🤖 AI 灵动智脑胶囊 (`Option + 1`)
- 悬浮胶囊随时唤出，支持 DeepSeek-V3/R1、Qwen、Claude 等模型无缝切换；
- 支持多模态图片拖拽分析与 AI Agent 待办建议一键审批上岛。

---

## ⌨️ 全局快捷键

| 快捷键 | 功能说明 |
| :--- | :--- |
| **`Option + ~`** | 一键展开 / 收起顶部刘海效率岛 |
| **`Option + 1`** | 随时呼出 / 隐藏桌面 AI 悬浮搜索胶囊 |
| **鼠标悬停刘海** | 丝滑展开效率岛（带防抖延迟） |

---

## 🛠️ 本地编译与运行

```bash
# 1. 克隆代码仓库
git clone https://github.com/wushaonan/AuraNotch.git
cd AuraNotch

# 2. 运行自动化单元测试 (8 个全覆盖测试套件)
swift test --disable-sandbox

# 3. 编译并打包原生 .app
./Scripts/build_app.sh

# 4. 启动应用
open build/AuraNotch.app
```

---

## 📄 开源许可证

本项目基于 [MIT License](LICENSE) 开源。欢迎提交 Issue 与 Pull Request 共同改进！
