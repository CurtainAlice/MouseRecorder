import SwiftUI
import AppKit

@main
struct MouseRecorderApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView(
                data: appDelegate.data,
                onRecordToggle: appDelegate.toggleRecording,
                onPlayToggle: appDelegate.togglePlayback,
                onStop: appDelegate.stopAll,
                onClear: appDelegate.clearRecording
            )
            .background(BackgroundView())
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 380, height: 520)
    }
}

// MARK: - AppDelegate
class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    @Published var data = RecordingData()

    private let recorder = EventRecorder()
    private let player = EventPlayer()
    private let hotKeyManager = HotKeyManager()

    override init() {
        super.init()

        // 配置录制回调
        recorder.onActionRecorded = { [weak self] action in
            DispatchQueue.main.async {
                self?.data.actions.append(action)
            }
        }

        // 配置回放回调
        player.onLoopUpdate = { [weak self] current, total in
            DispatchQueue.main.async {
                self?.data.currentLoop = current
                self?.data.totalLoops = total
            }
        }

        player.onPlaybackFinished = { [weak self] in
            DispatchQueue.main.async {
                self?.data.state = .idle
            }
        }

        // 安装全局快捷键
        hotKeyManager.onRecordToggle = { [weak self] in
            self?.toggleRecording()
        }
        hotKeyManager.onPlayToggle = { [weak self] in
            self?.togglePlayback()
        }
        hotKeyManager.install()
    }

    // MARK: - 录制控制
    func toggleRecording() {
        switch data.state {
        case .idle:
            startRecording()
        case .recording:
            stopRecording()
        default:
            break
        }
    }

    private func startRecording() {
        data.clear()
        data.state = .recording
        recorder.startRecording()
    }

    private func stopRecording() {
        let actions = recorder.stopRecording()
        data.actions = actions
        data.state = .idle
    }

    // MARK: - 回放控制
    func togglePlayback() {
        switch data.state {
        case .idle:
            startPlayback()
        case .playing:
            stopPlayback()
        default:
            break
        }
    }

    private func startPlayback() {
        guard !data.actions.isEmpty else { return }
        data.state = .playing
        data.currentLoop = 0
        player.play(
            actions: data.actions,
            loops: data.totalLoops,
            speed: data.speedMultiplier
        )
    }

    private func stopPlayback() {
        player.stop()
        data.state = .idle
    }

    // MARK: - 停止全部
    func stopAll() {
        if data.state == .recording {
            stopRecording()
        }
        if data.state == .playing {
            stopPlayback()
        }
    }

    // MARK: - 清除录制
    func clearRecording() {
        data.clear()
    }

    deinit {
        hotKeyManager.uninstall()
    }
}

// MARK: - 窗口背景
struct BackgroundView: View {
    var body: some View {
        Color(NSColor.windowBackgroundColor)
            .ignoresSafeArea()
    }
}
