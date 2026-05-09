# MouseRecorder

一个 macOS 原生鼠标动作录制回放工具。录制鼠标操作（移动、点击、滚轮），然后按录制轨迹自动回放。

## 功能

- **录制鼠标动作** — 移动、左键单击/双击、右键点击、滚轮
- **回放录制动作** — 按时间间隔精确回放，支持自定义循环次数
- **速度调节** — 0.5x ~ 3.0x 回放速度
- **全局快捷键** — `⌘⇧R` 录制启停，`⌘⇧P` 回放启停
- **动作列表** — 实时显示已录制动作的类型、坐标、时间

## 环境要求

- macOS 13.0+
- Swift 5.9+
- Xcode Command Line Tools

## 快速开始

### 编译运行

```bash
# 编译
swift build -c release

# 运行
.build/release/MouseRecorder
```

### 打包为 .app

```bash
# 一键打包（生成 MouseRecorder.app）
./package.sh

# 启动
open MouseRecorder.app
```

## 使用说明

1. 启动应用后，首次运行需要在 **系统设置 > 隐私与安全性 > 辅助功能** 中添加 MouseRecorder
2. 点击「开始录制」或按 `⌘⇧R`
3. 操作鼠标（移动、点击、滚动）
4. 点击「停止录制」或再次按 `⌘⇧R`
5. 设置回放次数和速度
6. 点击「开始回放」或按 `⌘⇧P`

## 快捷键

| 快捷键 | 功能 |
|--------|------|
| `⌘⇧R` | 开始/停止录制 |
| `⌘⇧P` | 开始/停止回放 |

## 项目结构

```
MouseRecorder/
├── Package.swift                    # SPM 构建配置
├── package.sh                       # 一键打包脚本
├── generate_icon.swift              # 图标生成工具
├── Sources/MouseRecorder/
│   ├── MouseRecorderApp.swift       # App 入口
│   ├── Models/
│   │   └── MouseAction.swift        # 数据模型
│   ├── Core/
│   │   ├── EventRecorder.swift      # CGEventTap 录制核心
│   │   ├── EventPlayer.swift        # CGEvent 回放核心
│   │   └── HotKeyManager.swift      # Carbon 全局快捷键
│   └── Views/
│       ├── ContentView.swift        # 主界面
│       ├── ControlBar.swift         # 控制按钮
│       └── ActionListView.swift     # 动作列表
```

## 技术实现

- **录制**: `CGEvent.tapCreate` 监听全局鼠标事件，在独立线程运行 RunLoop
- **回放**: `CGEvent.post` 发送鼠标事件，按时间戳间隔延迟执行
- **快捷键**: Carbon `RegisterEventHotKey` API 实现全局快捷键
- **UI**: SwiftUI 原生 macOS 窗口

## 许可证

MIT License
