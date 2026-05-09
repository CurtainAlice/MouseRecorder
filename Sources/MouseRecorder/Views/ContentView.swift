import SwiftUI

struct ContentView: View {
    @ObservedObject var data: RecordingData
    var onRecordToggle: () -> Void
    var onPlayToggle: () -> Void
    var onStop: () -> Void
    var onClear: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // 顶部状态栏
            StatusBar(state: data.state, currentLoop: data.currentLoop, totalLoops: data.totalLoops)

            Divider()

            // 设置区域
            SettingsPanel(data: data)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

            Divider()

            // 动作列表
            ActionListView(data: data)
                .frame(minHeight: 200)

            Divider()

            // 控制按钮
            ControlBar(
                data: data,
                onRecordToggle: onRecordToggle,
                onPlayToggle: onPlayToggle,
                onStop: onStop,
                onClear: onClear
            )

            Divider()

            // 快捷键提示
            HotKeyHint()
        }
        .frame(width: 380, height: 520)
    }
}

// MARK: - 状态栏
struct StatusBar: View {
    let state: AppState
    let currentLoop: Int
    let totalLoops: Int

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
                .shadow(color: statusColor.opacity(0.5), radius: 3)

            Text(statusText)
                .font(.system(.body, design: .rounded))
                .fontWeight(.semibold)
                .foregroundColor(.primary)

            if state == .playing && totalLoops > 1 {
                Text("(\(currentLoop)/\(totalLoops))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(statusColor.opacity(0.05))
    }

    private var statusColor: Color {
        switch state {
        case .idle: return .gray
        case .recording: return .red
        case .playing: return .blue
        }
    }

    private var statusText: String {
        switch state {
        case .idle: return "就绪"
        case .recording: return "录制中..."
        case .playing: return "回放中..."
        }
    }
}

// MARK: - 设置面板
struct SettingsPanel: View {
    @ObservedObject var data: RecordingData

    var body: some View {
        HStack(spacing: 20) {
            // 回放次数
            VStack(alignment: .leading, spacing: 4) {
                Text("回放次数")
                    .font(.caption)
                    .foregroundColor(.secondary)
                HStack(spacing: 4) {
                    Button(action: { if data.totalLoops > 1 { data.totalLoops -= 1 } }) {
                        Image(systemName: "minus.circle")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .disabled(data.state != .idle)

                    Text("\(data.totalLoops)")
                        .font(.system(.body, design: .monospaced))
                        .frame(width: 30)

                    Button(action: { data.totalLoops += 1 }) {
                        Image(systemName: "plus.circle")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .disabled(data.state != .idle)
                }
            }

            Spacer()

            // 回放速度
            VStack(alignment: .leading, spacing: 4) {
                Text("回放速度")
                    .font(.caption)
                    .foregroundColor(.secondary)
                HStack(spacing: 4) {
                    Text(String(format: "%.1fx", data.speedMultiplier))
                        .font(.system(.body, design: .monospaced))
                        .frame(width: 35)

                    Slider(value: $data.speedMultiplier, in: 0.5...3.0, step: 0.1)
                        .frame(width: 100)
                        .disabled(data.state != .idle)
                }
            }
        }
    }
}

// MARK: - 快捷键提示
struct HotKeyHint: View {
    var body: some View {
        HStack(spacing: 16) {
            HotKeyBadge(keys: "⌘⇧R", label: "录制")
            HotKeyBadge(keys: "⌘⇧P", label: "回放")
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
    }
}

struct HotKeyBadge: View {
    let keys: String
    let label: String

    var body: some View {
        HStack(spacing: 4) {
            Text(keys)
                .font(.caption.monospaced())
                .fontWeight(.medium)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(
            Capsule()
                .fill(Color.gray.opacity(0.1))
        )
    }
}
