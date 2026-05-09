import Foundation
import CoreGraphics

// MARK: - 鼠标事件类型
enum ActionType: String, Codable, CaseIterable, Identifiable {
    case move = "移动"
    case leftClick = "左键单击"
    case leftDoubleClick = "左键双击"
    case rightClick = "右键单击"
    case scrollUp = "滚轮上"
    case scrollDown = "滚轮下"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .move: return "arrow.up.and.down.and.arrow.left.and.right"
        case .leftClick: return "cursorarrow.click.2"
        case .leftDoubleClick: return "cursorarrow.motionlines"
        case .rightClick: return "cursorarrow.click.2"
        case .scrollUp: return "scroll"
        case .scrollDown: return "scroll"
        }
    }
}

// MARK: - 鼠标事件数据模型
struct MouseAction: Identifiable, Codable {
    let id: UUID
    let type: ActionType
    let x: Double
    let y: Double
    let timestamp: TimeInterval // 相对于录制开始的偏移（秒）
    let clickCount: Int

    init(type: ActionType, x: Double, y: Double, timestamp: TimeInterval, clickCount: Int = 1) {
        self.id = UUID()
        self.type = type
        self.x = x
        self.y = y
        self.timestamp = timestamp
        self.clickCount = clickCount
    }
}

// MARK: - 应用状态
enum AppState: Equatable {
    case idle
    case recording
    case playing
}

// MARK: - 录制数据
class RecordingData: ObservableObject {
    @Published var actions: [MouseAction] = []
    @Published var state: AppState = .idle
    @Published var currentLoop: Int = 0
    @Published var totalLoops: Int = 1
    @Published var speedMultiplier: Double = 1.0

    var totalDuration: TimeInterval {
        guard let last = actions.last else { return 0 }
        return last.timestamp
    }

    var actionCount: Int { actions.count }

    func clear() {
        actions.removeAll()
        currentLoop = 0
    }
}
