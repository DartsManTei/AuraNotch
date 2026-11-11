import Foundation

public enum PomodoroPhase: String, CaseIterable, Codable, Identifiable, Sendable {
    case focus = "focus"
    case shortBreak = "shortBreak"
    case longBreak = "longBreak"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .focus: return "深度专注"
        case .shortBreak: return "短休放松"
        case .longBreak: return "长休充电"
        }
    }

    public var badgeSymbol: String {
        switch self {
        case .focus: return "flame.fill"
        case .shortBreak: return "cup.and.saucer.fill"
        case .longBreak: return "leaf.fill"
        }
    }
}

public struct PomodoroConfiguration: Codable, Equatable, Sendable {
    public var focusMinutes: Int
    public var shortBreakMinutes: Int
    public var longBreakMinutes: Int
    public var cyclesBeforeLongBreak: Int
    public var autoStartNextPhase: Bool
    public var playSoundOnCompletion: Bool

    public init(
        focusMinutes: Int = 25,
        shortBreakMinutes: Int = 5,
        longBreakMinutes: Int = 15,
        cyclesBeforeLongBreak: Int = 4,
        autoStartNextPhase: Bool = true,
        playSoundOnCompletion: Bool = true
    ) {
        self.focusMinutes = max(1, min(120, focusMinutes))
        self.shortBreakMinutes = max(1, min(60, shortBreakMinutes))
        self.longBreakMinutes = max(1, min(90, longBreakMinutes))
        self.cyclesBeforeLongBreak = max(2, min(10, cyclesBeforeLongBreak))
        self.autoStartNextPhase = autoStartNextPhase
        self.playSoundOnCompletion = playSoundOnCompletion
    }

    public func durationSeconds(for phase: PomodoroPhase) -> Int {
        switch phase {
        case .focus: return focusMinutes * 60
        case .shortBreak: return shortBreakMinutes * 60
        case .longBreak: return longBreakMinutes * 60
        }
    }
}

public struct PomodoroSessionRecord: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var phase: PomodoroPhase
    public var durationMinutes: Int
    public var linkedTodoId: UUID?
    public var linkedTodoTitle: String?
    public var completedAt: Date

    public init(
        id: UUID = UUID(),
        phase: PomodoroPhase = .focus,
        durationMinutes: Int,
        linkedTodoId: UUID? = nil,
        linkedTodoTitle: String? = nil,
        completedAt: Date = Date()
    ) {
        self.id = id
        self.phase = phase
        self.durationMinutes = durationMinutes
        self.linkedTodoId = linkedTodoId
        self.linkedTodoTitle = linkedTodoTitle
        self.completedAt = completedAt
    }
}
