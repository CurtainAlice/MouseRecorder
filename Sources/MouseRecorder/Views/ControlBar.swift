import SwiftUI

struct ControlBar: View {
    @ObservedObject var data: RecordingData
    var onRecordToggle: () -> Void
    var onPlayToggle: () -> Void
    var onStop: () -> Void
    var onClear: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // 录制按钮
            Button(action: onRecordToggle) {
                HStack(spacing: 6) {
                    Image(systemName: data.state == .recording ? "stop.circle.fill" : "circle.circle.fill")
                        .foregroundColor(data.state == .recording ? .white : .red)
                    Text(data.state == .recording ? "停止录制" : "开始录制")
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(data.state == .recording ? Color.red : Color.red.opacity(0.1))
                )
                .foregroundColor(data.state == .recording ? .white : .red)
            }
            .buttonStyle(.plain)
            .disabled(data.state == .playing)

            // 回放按钮
            Button(action: onPlayToggle) {
                HStack(spacing: 6) {
                    Image(systemName: data.state == .playing ? "stop.circle.fill" : "play.circle.fill")
                        .foregroundColor(data.state == .playing ? .white : .blue)
                    Text(data.state == .playing ? "停止回放" : "开始回放")
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(data.state == .playing ? Color.blue : Color.blue.opacity(0.1))
                )
                .foregroundColor(data.state == .playing ? .white : .blue)
            }
            .buttonStyle(.plain)
            .disabled(data.state == .recording || data.actions.isEmpty)

            // 清除按钮
            Button(action: onClear) {
                Image(systemName: "trash")
                    .frame(width: 36, height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.gray.opacity(0.1))
                    )
            }
            .buttonStyle(.plain)
            .disabled(data.state != .idle || data.actions.isEmpty)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}
