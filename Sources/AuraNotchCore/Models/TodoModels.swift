import Foundation

public enum TodoPriority: String, CaseIterable, Codable, Identifiable, Comparable, Sendable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case urgent = "urgent"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .low: return "普通"
        case .medium: return "重要"
        case .high: return "高优"
        case .urgent: return "紧急"
        }
    }

    public var rank: Int {
        switch self {
        case .low: return 0
        case .medium: return 1
        case .high: return 2
        case .urgent: return 3
        }
    }

    public static func < (lhs: TodoPriority, rhs: TodoPriority) -> Bool {
        lhs.rank < rhs.rank
    }
}

public enum TodoStatus: String, CaseIterable, Codable, Identifiable, Sendable {
    case backlog = "backlog"
    case inProgress = "inProgress"
    case completed = "completed"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .backlog: return "待办计划"
        case .inProgress: return "进行中"
        case .completed: return "已完成"
        }
    }
}

public enum TodoFilterMode: String, CaseIterable, Codable, Identifiable, Sendable {
    case all = "all"
    case pending = "pending"
    case inProgress = "inProgress"
    case completed = "completed"
    case highPriority = "highPriority"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .all: return "全部"
        case .pending: return "未完成"
        case .inProgress: return "进行中"
        case .completed: return "已完成"
        case .highPriority: return "高优/紧急"
        }
    }
}

public enum TodoSortOrder: String, CaseIterable, Codable, Identifiable, Sendable {
    case priorityDesc = "priorityDesc"
    case priorityAsc = "priorityAsc"
    case dueDateAsc = "dueDateAsc"
    case dueDateDesc = "dueDateDesc"
    case createdDesc = "createdDesc"
    case createdAsc = "createdAsc"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .priorityDesc: return "优先级最高在前"
        case .priorityAsc: return "优先级最低在前"
        case .dueDateAsc: return "截止时间由近到远"
        case .dueDateDesc: return "截止时间由远到近"
        case .createdDesc: return "最新创建在前"
        case .createdAsc: return "最早创建在前"
        }
    }
}

public enum CalendarViewSpan: String, CaseIterable, Codable, Identifiable, Sendable {
    case day = "day"
    case week = "week"
    case month = "month"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .day: return "按日时间线"
        case .week: return "按周视图"
        case .month: return "按月打卡日历"
        }
    }
}

public struct TodoItem: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var title: String
    public var notes: String
    public var categoryTag: String
    public var priority: TodoPriority
    public var status: TodoStatus
    public var dueDate: Date
    public var createdAt: Date
    public var completedAt: Date?
    public var estimatedPomodoros: Int
    public var completedPomodoros: Int
    public var isExpandedInIsland: Bool

    public var isCompleted: Bool {
        status == .completed
    }

    public init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        categoryTag: String = "工作",
        priority: TodoPriority = .medium,
        status: TodoStatus = .backlog,
        dueDate: Date = Date(),
        createdAt: Date = Date(),
        completedAt: Date? = nil,
        estimatedPomodoros: Int = 2,
        completedPomodoros: Int = 0,
        isExpandedInIsland: Bool = false
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.categoryTag = categoryTag
        self.priority = priority
        self.status = status
        self.dueDate = dueDate
        self.createdAt = createdAt
        self.completedAt = completedAt
        self.estimatedPomodoros = estimatedPomodoros
        self.completedPomodoros = completedPomodoros
        self.isExpandedInIsland = isExpandedInIsland
    }
}

/// Represents a single day cell in the Calendar & Habit/Focus Check-In Grid.
/// Always includes explicit `dayNumber` so users never see unnumbered green blocks.
public struct CalendarDayCheckInCell: Identifiable, Equatable, Sendable {
    public var id: String
    public var date: Date
    public var dayNumber: Int
    public var weekdayShortName: String
    public var isCurrentMonth: Bool
    public var isToday: Bool
    public var completedTasksCount: Int
    public var totalTasksCount: Int
    public var focusMinutes: Int

    /// Intensity 0...4 for visual check-in badge alongside the explicit date number
    public var checkInIntensity: Int {
        let score = completedTasksCount * 20 + focusMinutes
        if score == 0 { return 0 }
        if score < 25 { return 1 }
        if score < 50 { return 2 }
        if score < 90 { return 3 }
        return 4
    }

    public init(
        id: String,
        date: Date,
        dayNumber: Int,
        weekdayShortName: String,
        isCurrentMonth: Bool,
        isToday: Bool,
        completedTasksCount: Int,
        totalTasksCount: Int,
        focusMinutes: Int
    ) {
        self.id = id
        self.date = date
        self.dayNumber = dayNumber
        self.weekdayShortName = weekdayShortName
        self.isCurrentMonth = isCurrentMonth
        self.isToday = isToday
        self.completedTasksCount = completedTasksCount
        self.totalTasksCount = totalTasksCount
        self.focusMinutes = focusMinutes
    }
}

public struct CalendarGridGenerator {
    private static let weekdayLabels = ["日", "一", "二", "三", "四", "五", "六"]

    public static func generateCells(
        for span: CalendarViewSpan,
        referenceDate: Date,
        todos: [TodoItem],
        focusMinutesByDayKey: [String: Int],
        calendar: Calendar = .current
    ) -> [CalendarDayCheckInCell] {
        switch span {
        case .day:
            return [makeCell(for: referenceDate, isCurrentMonth: true, referenceDate: referenceDate, todos: todos, focusMinutesByDayKey: focusMinutesByDayKey, calendar: calendar)]
        case .week:
            let startOfDay = calendar.startOfDay(for: referenceDate)
            let weekday = calendar.component(.weekday, from: startOfDay) // 1 = Sun ... 7 = Sat
            let offsetToMonday = (weekday + 5) % 7
            guard let monday = calendar.date(byAdding: .day, value: -offsetToMonday, to: startOfDay) else {
                return []
            }
            return (0..<7).compactMap { offset in
                guard let day = calendar.date(byAdding: .day, value: offset, to: monday) else { return nil }
                return makeCell(for: day, isCurrentMonth: true, referenceDate: referenceDate, todos: todos, focusMinutesByDayKey: focusMinutesByDayKey, calendar: calendar)
            }
        case .month:
            let comps = calendar.dateComponents([.year, .month], from: referenceDate)
            guard let firstOfMonth = calendar.date(from: comps),
                  let range = calendar.range(of: .day, in: .month, for: firstOfMonth) else {
                return []
            }
            let firstWeekday = calendar.component(.weekday, from: firstOfMonth) // 1=Sun..7=Sat
            let leadingDays = (firstWeekday + 5) % 7 // Monday-first alignment
            let totalCells = ((leadingDays + range.count + 6) / 7) * 7
            guard let gridStart = calendar.date(byAdding: .day, value: -leadingDays, to: firstOfMonth) else {
                return []
            }
            return (0..<totalCells).compactMap { idx in
                guard let date = calendar.date(byAdding: .day, value: idx, to: gridStart) else { return nil }
                let isSameMonth = calendar.isDate(date, equalTo: firstOfMonth, toGranularity: .month)
                return makeCell(for: date, isCurrentMonth: isSameMonth, referenceDate: referenceDate, todos: todos, focusMinutesByDayKey: focusMinutesByDayKey, calendar: calendar)
            }
        }
    }

    public static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", comps.year ?? 2026, comps.month ?? 1, comps.day ?? 1)
    }

    private static func makeCell(
        for date: Date,
        isCurrentMonth: Bool,
        referenceDate: Date,
        todos: [TodoItem],
        focusMinutesByDayKey: [String: Int],
        calendar: Calendar
    ) -> CalendarDayCheckInCell {
        let dayNum = calendar.component(.day, from: date)
        let weekdayIdx = max(0, min(6, calendar.component(.weekday, from: date) - 1))
        let key = dayKey(for: date, calendar: calendar)
        let matchingTodos = todos.filter { calendar.isDate($0.dueDate, inSameDayAs: date) }
        let completedCount = matchingTodos.filter { $0.isCompleted }.count
        let focusMins = focusMinutesByDayKey[key] ?? 0

        return CalendarDayCheckInCell(
            id: key,
            date: date,
            dayNumber: dayNum,
            weekdayShortName: weekdayLabels[weekdayIdx],
            isCurrentMonth: isCurrentMonth,
            isToday: calendar.isDateInToday(date),
            completedTasksCount: completedCount,
            totalTasksCount: matchingTodos.count,
            focusMinutes: focusMins
        )
    }
}
