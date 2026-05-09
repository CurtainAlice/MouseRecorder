import Foundation
import Carbon

class HotKeyManager {
    private var recordHotKeyRef: EventHotKeyRef?
    private var playHotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?

    var onRecordToggle: (() -> Void)?
    var onPlayToggle: (() -> Void)?

    // MARK: - 安装快捷键
    func install() {
        // 安装事件处理器
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        InstallEventHandler(
            GetApplicationEventTarget(),
            { (_, event, refcon) -> OSStatus in
                guard let refcon = refcon else { return OSStatus(eventNotHandledErr) }
                let manager = Unmanaged<HotKeyManager>.fromOpaque(refcon).takeUnretainedValue()
                manager.handleHotKey(event: event)
                return noErr
            },
            1,
            &eventType,
            Unmanaged.passUnretained(self).toOpaque(),
            &eventHandlerRef
        )

        // ⌘+Shift+R: 录制 (hotKeyID 1)
        let recordHotKeyID = EventHotKeyID(signature: fourCharCode("MRRC"), id: 1)
        RegisterEventHotKey(
            UInt32(kVK_ANSI_R),
            UInt32(cmdKey | shiftKey),
            recordHotKeyID,
            GetApplicationEventTarget(),
            0,
            &recordHotKeyRef
        )

        // ⌘+Shift+P: 回放 (hotKeyID 2)
        let playHotKeyID = EventHotKeyID(signature: fourCharCode("MRPL"), id: 2)
        RegisterEventHotKey(
            UInt32(kVK_ANSI_P),
            UInt32(cmdKey | shiftKey),
            playHotKeyID,
            GetApplicationEventTarget(),
            0,
            &playHotKeyRef
        )
    }

    // MARK: - 卸载快捷键
    func uninstall() {
        if let ref = recordHotKeyRef {
            UnregisterEventHotKey(ref)
        }
        if let ref = playHotKeyRef {
            UnregisterEventHotKey(ref)
        }
        if let ref = eventHandlerRef {
            RemoveEventHandler(ref)
        }
    }

    // MARK: - 处理快捷键事件
    private func handleHotKey(event: EventRef?) {
        guard let event = event else { return }

        var hotKeyID = EventHotKeyID()
        GetEventParameter(
            event,
            EventParamName(kEventParamDirectObject),
            EventParamType(typeEventHotKeyID),
            nil,
            MemoryLayout<EventHotKeyID>.size,
            nil,
            &hotKeyID
        )

        switch hotKeyID.id {
        case 1:
            DispatchQueue.main.async {
                self.onRecordToggle?()
            }
        case 2:
            DispatchQueue.main.async {
                self.onPlayToggle?()
            }
        default:
            break
        }
    }
}

// MARK: - 辅助函数
private func fourCharCode(_ string: String) -> FourCharCode {
    var result: FourCharCode = 0
    for char in string.utf8.prefix(4) {
        result = (result << 8) + FourCharCode(char)
    }
    return result
}
