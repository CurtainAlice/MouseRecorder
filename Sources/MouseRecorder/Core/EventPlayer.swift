import Foundation
import CoreGraphics

class EventPlayer {
    private var isPlayingFlag = false
    private var currentLoop = 0
    private var totalLoops = 1
    private var speedMultiplier: Double = 1.0

    var onLoopUpdate: ((Int, Int) -> Void)?
    var onPlaybackFinished: (() -> Void)?

    var isPlaying: Bool { isPlayingFlag }

    // MARK: - 停止
    func stop() {
        isPlayingFlag = false
    }

    // MARK: - 回放
    func play(actions: [MouseAction], loops: Int, speed: Double) {
        guard !actions.isEmpty else { return }

        isPlayingFlag = true
        currentLoop = 0
        totalLoops = loops
        speedMultiplier = speed

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            for loop in 0..<self.totalLoops {
                guard self.isPlayingFlag else { break }

                self.currentLoop = loop + 1
                DispatchQueue.main.async {
                    self.onLoopUpdate?(self.currentLoop, self.totalLoops)
                }

                self.playOnce(actions: actions)

                // 循环间等待 0.5 秒
                if loop < self.totalLoops - 1 && self.isPlayingFlag {
                    Thread.sleep(forTimeInterval: 0.5)
                }
            }

            self.isPlayingFlag = false
            DispatchQueue.main.async {
                self.onPlaybackFinished?()
            }
        }
    }

    // MARK: - 单次回放
    private func playOnce(actions: [MouseAction]) {
        guard let first = actions.first else { return }

        // 移动到起始位置
        moveTo(x: first.x, y: first.y)

        var previousTimestamp = first.timestamp

        for action in actions {
            guard isPlayingFlag else { break }

            // 按时间间隔延迟
            let delay = (action.timestamp - previousTimestamp) / speedMultiplier
            if delay > 0 {
                Thread.sleep(forTimeInterval: delay)
            }
            previousTimestamp = action.timestamp

            // 执行动作
            switch action.type {
            case .move:
                moveTo(x: action.x, y: action.y)

            case .leftClick:
                clickAt(x: action.x, y: action.y, button: .left)

            case .leftDoubleClick:
                doubleClickAt(x: action.x, y: action.y)

            case .rightClick:
                clickAt(x: action.x, y: action.y, button: .right)

            case .scrollUp:
                scrollTo(x: action.x, y: action.y, delta: 1)

            case .scrollDown:
                scrollTo(x: action.x, y: action.y, delta: -1)
            }
        }
    }

    // MARK: - 鼠标操作
    private func moveTo(x: Double, y: Double) {
        let point = CGPoint(x: x, y: y)
        guard let event = CGEvent(
            mouseEventSource: nil,
            mouseType: .mouseMoved,
            mouseCursorPosition: point,
            mouseButton: .left
        ) else { return }
        event.post(tap: .cghidEventTap)
    }

    private func clickAt(x: Double, y: Double, button: CGMouseButton) {
        let point = CGPoint(x: x, y: y)
        let downType: CGEventType = button == .left ? .leftMouseDown : .rightMouseDown
        let upType: CGEventType = button == .left ? .leftMouseUp : .rightMouseUp

        if let downEvent = CGEvent(
            mouseEventSource: nil,
            mouseType: downType,
            mouseCursorPosition: point,
            mouseButton: button
        ) {
            downEvent.post(tap: .cghidEventTap)
        }

        Thread.sleep(forTimeInterval: 0.05)

        if let upEvent = CGEvent(
            mouseEventSource: nil,
            mouseType: upType,
            mouseCursorPosition: point,
            mouseButton: button
        ) {
            upEvent.post(tap: .cghidEventTap)
        }
    }

    private func doubleClickAt(x: Double, y: Double) {
        clickAt(x: x, y: y, button: .left)
        Thread.sleep(forTimeInterval: 0.08)
        clickAt(x: x, y: y, button: .left)
    }

    private func scrollTo(x: Double, y: Double, delta: Int32) {
        // CGEventCreateScrollWheelEvent 是 C 变参函数，Swift 无法直接调用
        // 通过 unsafeBitCast 桥接 CGEventCreateScrollWheelEvent2 (macOS 10.13+)
        let point = CGPoint(x: x, y: y)
        let source = CGEventSource(stateID: .hidSystemState)

        // 函数签名: (CGEventSourceRef?, CGScrollEventUnit, UInt32, Int32, Int32, Int32) -> CGEventRef?
        typealias ScrollWheelFunc = @convention(c) (CGEventSource?, CGScrollEventUnit, UInt32, Int32, Int32, Int32) -> CGEvent?
        let scrollFunc = unsafeBitCast(
            dlsym(dlopen(nil, RTLD_NOW), "CGEventCreateScrollWheelEvent2"),
            to: ScrollWheelFunc.self
        )

        if let scrollEvent = scrollFunc(source, .line, 1, delta, 0, 0) {
            scrollEvent.location = point
            scrollEvent.post(tap: .cghidEventTap)
        }
    }
}
