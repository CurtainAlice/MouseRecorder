import SwiftUI

struct ActionListView: View {
    @ObservedObject var data: RecordingData

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 标题栏
            HStack {
                Text("已录制动作")
                    .font(.headline)
                    .foregroundColor(.primary)

                Spacer()

                if !data.actions.isEmpty {
                    Text("\(data.actionCount) 步")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(Color.blue.opacity(0.1))
                        )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            if data.actions.isEmpty {
                // 空状态
                VStack(spacing: 12) {
                    Image(systemName: "cursorarrow.motionlines")
                        .font(.system(size: 32))
                        .foregroundColor(.gray.opacity(0.4))
                    Text("暂无录制动作")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("点击「开始录制」或按 ⌘⇧R")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.vertical, 30)
            } else {
                // 动作列表
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(Array(data.actions.enumerated()), id: \.element.id) { index, action in
                            ActionRow(index: index, action: action)
                        }
                    }
                    .padding(.horizontal, 12)
                }
            }
        }
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(10)
    }
}

struct ActionRow: View {
    let index: Int
    let action: MouseAction

    var body: some View {
        HStack(spacing: 10) {
            // 序号
            Text("\(index + 1)")
                .font(.caption.monospacedDigit())
                .foregroundColor(.secondary)
                .frame(width: 28, alignment: .trailing)

            // 类型图标
            Image(systemName: iconForType(action.type))
                .font(.system(size: 12))
                .foregroundColor(colorForType(action.type))
                .frame(width: 20)

            // 类型名称
            Text(action.type.rawValue)
                .font(.subheadline)
                .foregroundColor(.primary)

            Spacer()

            // 坐标
            Text("\(Int(action.x)), \(Int(action.y))")
                .font(.caption.monospacedDigit())
                .foregroundColor(.secondary)

            // 时间
            Text(String(format: "%.2fs", action.timestamp))
                .font(.caption.monospacedDigit())
                .foregroundColor(.secondary)
                .frame(width: 50, alignment: .trailing)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color(NSColor.controlBackgroundColor).opacity(0.5))
        )
    }

    private func iconForType(_ type: ActionType) -> String {
        switch type {
        case .move: return "arrow.up.right"
        case .leftClick: return "cursorarrow.click.2"
        case .leftDoubleClick: return "cursorarrow.motionlines"
        case .rightClick: return "cursorarrow.right.to.line"
        case .scrollUp: return "chevron.up"
        case .scrollDown: return "chevron.down"
        }
    }

    private func colorForType(_ type: ActionType) -> Color {
        switch type {
        case .move: return .gray
        case .leftClick, .leftDoubleClick: return .blue
        case .rightClick: return .orange
        case .scrollUp, .scrollDown: return .purple
        }
    }
}
