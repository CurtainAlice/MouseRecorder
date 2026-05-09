import Foundation
import CoreGraphics

class EventRecorder {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var tapThread: Thread?
    private var keepAliveTimer: CFRunLoopTimer?
    private var startTime: Date?
    private var recordedActions: [MouseAction] = []
    private var lastClickTime: TimeInterval = 0
    private var lastClickPoint: CGPoint = .zero
    private let doubleClickThreshold: TimeInterval = 0.3
    private let doubleClickDistance: CGFloat = 5.0

    // 保持 Unmanaged 引用存活，防止回调指针悬空
    private var selfRef: Unmanaged<EventRecorder>?

    var onActionRecorded: ((MouseAction) -> Void)?

    // MARK: - 开始录制
    func startRecording() {
        recordedActions.removeAll()
        startTime = Date()

        let eventMask: CGEventMask = (
            (1 << CGEventType.mouseMoved.rawValue) |
            (1 << CGEventType.leftMouseDown.rawValue) |
            (1 << CGEventType.leftMouseUp.rawValue) |
            (1 << CGEventType.rightMouseDown.rawValue) |
            (1 << CGEventType.rightMouseUp.rawValue) |
            (1 << CGEventType.scrollWheel.rawValue)
        )

        // 保持引用存活
        selfRef = Unmanaged.passRetained(self)
        let selfPtr = selfRef!.toOpaque()

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: eventMask,
            callback: { _, _, event, refcon -> Unmanaged<CGEvent>? in
                guard let refcon = refcon else { return Unmanaged.passUnretained(event) }
                let recorder = Unmanaged<EventRecorder>.fromOpaque(refcon).takeUnretainedValue()
                recorder.handleEvent(event)
                return Unmanaged.passUnretained(event)
            },
            userInfo: selfPtr
        ) else {
            print("[错误] 无法创建事件监听器，请授予辅助功能权限")
            selfRef?.release()
            selfRef = nil
            return
        }

        eventTap = tap
        print("[录制] CGEventTap 创建成功")

        // 在独立线程运行事件监听
        let thread = Thread { [weak self] in
            guard let self = self else { return }

            // 获取当前线程的 RunLoop
            guard let cfRunLoop = RunLoop.current.getCFRunLoop() as CFRunLoop? else {
                print("[错误] 无法获取线程 RunLoop")
                return
            }

            // 添加事件源
            let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
            self.runLoopSource = source
            CFRunLoopAddSource(cfRunLoop, source, .commonModes)

            // 添加一个空的 timer 保持 RunLoop 活跃（防止 RunLoop 无源时退出）
            var context = CFRunLoopTimerContext()
            context.info = Unmanaged.passUnretained(self).toOpaque()
            let timer = CFRunLoopTimerCreate(
                kCFAllocatorDefault,
                CFAbsoluteTimeGetCurrent() + 1.0,  // 1秒后首次触发
                1.0,                                  // 每秒重复
                0, 0,
                { _, _ in },
                &context
            )
            self.keepAliveTimer = timer
            CFRunLoopAddTimer(cfRunLoop, timer, .commonModes)

            // 启用事件 tap
            CGEvent.tapEnable(tap: tap, enable: true)

            print("[录制] 事件监听线程已启动，RunLoop 运行中")

            // 保持 RunLoop 运行直到线程被取消
            while !Thread.current.isCancelled {
                CFRunLoopRunInMode(.defaultMode, 0.5, true)
            }

            print("[录制] 事件监听线程已退出")

            // 清理
            if let timer = self.keepAliveTimer {
                CFRunLoopRemoveTimer(cfRunLoop, timer, .commonModes)
                self.keepAliveTimer = nil
            }
            if let source = self.runLoopSource {
                CFRunLoopRemoveSource(cfRunLoop, source, .commonModes)
                self.runLoopSource = nil
            }
        }
        thread.name = "com.mouserecorder.eventtap"
        thread.qualityOfService = .userInitiated
        tapThread = thread
        thread.start()

        print("[录制] 事件监听已启动")
    }

    // MARK: - 停止录制
    func stopRecording() -> [MouseAction] {
        tapThread?.cancel()
        tapThread = nil

        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        eventTap = nil
        runLoopSource = nil
        keepAliveTimer = nil
        startTime = nil

        selfRef?.release()
        selfRef = nil

        print("[录制] 已停止，共录制 \(recordedActions.count) 个动作")
        return recordedActions
    }

    // MARK: - 处理事件
    private func handleEvent(_ event: CGEvent) {
        guard let startTime = startTime else { return }

        let timestamp = Date().timeIntervalSince(startTime)
        let location = event.location
        let type = event.type

        switch type {
        case .mouseMoved:
            let action = MouseAction(type: .move, x: location.x, y: location.y, timestamp: timestamp)
            recordedActions.append(action)
            onActionRecorded?(action)

        case .leftMouseDown:
            let timeSinceLastClick = timestamp - lastClickTime
            let distance = hypot(location.x - lastClickPoint.x, location.y - lastClickPoint.y)

            if timeSinceLastClick < doubleClickThreshold && distance < doubleClickDistance {
                if let lastIndex = recordedActions.indices.last,
                   recordedActions[lastIndex].type == .leftClick {
                    recordedActions.removeLast()
                    let action = MouseAction(type: .leftDoubleClick, x: location.x, y: location.y, timestamp: timestamp)
                    recordedActions.append(action)
                    onActionRecorded?(action)
                }
            } else {
                let action = MouseAction(type: .leftClick, x: location.x, y: location.y, timestamp: timestamp)
                recordedActions.append(action)
                onActionRecorded?(action)
            }
            lastClickTime = timestamp
            lastClickPoint = location

        case .rightMouseDown:
            let action = MouseAction(type: .rightClick, x: location.x, y: location.y, timestamp: timestamp)
            recordedActions.append(action)
            onActionRecorded?(action)

        case .scrollWheel:
            let scrollDelta = event.getDoubleValueField(.scrollWheelEventPointDeltaAxis1)
            if scrollDelta != 0 {
                let actionType: ActionType = scrollDelta > 0 ? .scrollDown : .scrollUp
                let action = MouseAction(type: actionType, x: location.x, y: location.y, timestamp: timestamp)
                recordedActions.append(action)
                onActionRecorded?(action)
            }

        default:
            break
        }
    }
}
