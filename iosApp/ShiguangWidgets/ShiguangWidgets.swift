import Foundation
import SwiftUI
import WidgetKit

@main
struct ShiguangWidgetBundle: WidgetBundle {
    var body: some Widget {
        ScheduleWidget(layout: .next)
        ScheduleWidget(layout: .compact)
        ScheduleWidget(layout: .today)
        ScheduleWidget(layout: .doubleDays)
        ScheduleWidget(layout: .vertical)
    }
}

struct ScheduleEntry: TimelineEntry {
    let date: Date
    let calendar: Calendar
    let snapshot: ScheduleSnapshot?

    var today: ScheduleDay { snapshot?.day(at: date, calendar: calendar) ?? .unconfigured }

    var tomorrowDate: Date {
        let midnight = calendar.startOfDay(for: date)
        return calendar.date(byAdding: .day, value: 1, to: midnight) ?? midnight
    }

    var tomorrow: ScheduleDay { snapshot?.day(at: tomorrowDate, calendar: calendar) ?? .unconfigured }
}

struct ScheduleProvider: TimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry {
        let now = Date()
        let calendar = WidgetDate.calendar()
        return ScheduleEntry(date: now, calendar: calendar, snapshot: preview(on: now, calendar: calendar))
    }

    func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
        let now = Date()
        let calendar = WidgetDate.calendar()
        let snapshot = loadSnapshot() ?? (context.isPreview ? preview(on: now, calendar: calendar) : nil)
        completion(ScheduleEntry(date: now, calendar: calendar, snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
        let now = Date()
        let calendar = WidgetDate.calendar()
        let snapshot = loadSnapshot()
        let dates = snapshot?.timelineDates(after: now, calendar: calendar) ?? [now]
        let entries = dates.map { ScheduleEntry(date: $0, calendar: calendar, snapshot: snapshot) }
        let retry = now.addingTimeInterval(60 * 60)
        let nextDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now))
        let nextRefresh = snapshot == nil ? retry : (nextDay ?? retry).addingTimeInterval(15 * 60)
        completion(Timeline(entries: entries, policy: .after(nextRefresh)))
    }

    private func loadSnapshot() -> ScheduleSnapshot? {
        guard let appGroup = Bundle.main.object(forInfoDictionaryKey: "ScheduleAppGroup") as? String,
              !appGroup.isEmpty,
              let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)
        else { return nil }

        return try? ScheduleSnapshot.load(from: container.appendingPathComponent(ScheduleSnapshot.filename))
    }

    private func preview(on now: Date, calendar: Calendar) -> ScheduleSnapshot {
        let today = WidgetDate.dayKey(now, calendar: calendar)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now
        let tomorrowKey = WidgetDate.dayKey(tomorrow, calendar: calendar)
        let start = calendar.date(byAdding: .day, value: -14, to: now) ?? now
        let math = CourseSnapshot(
            id: "preview-math", name: "高等数学（上）", formattedName: "高等数学(上)", widgetShortName: "高数",
            teacher: "张老师", position: "教学楼 A203", startTime: "00:00", endTime: "23:59",
            isSkipped: false, date: today, colorIndex: 0
        )
        let networks = CourseSnapshot(
            id: "preview-networks", name: "计算机网络", formattedName: nil, widgetShortName: nil,
            teacher: "李老师", position: "实验楼 402", startTime: "10:20", endTime: "11:55",
            isSkipped: false, date: tomorrowKey, colorIndex: 1
        )
        return ScheduleSnapshot(
            semesterStartDate: WidgetDate.dayKey(start, calendar: calendar),
            semesterTotalWeeks: 20,
            firstDayOfWeek: 1,
            dataThroughDate: tomorrowKey,
            courses: [math, networks],
            colors: [
                CourseColorSnapshot(lightArgb: "FFFF9B62", darkArgb: "FFD78043"),
                CourseColorSnapshot(lightArgb: "FF5DB1E5", darkArgb: "FF559CCC")
            ]
        )
    }
}

enum WidgetLayout: String {
    case next = "NextCourseWidget"
    case compact = "CompactCoursesWidget"
    case today = "TodayCoursesWidget"
    case doubleDays = "TwoDayWidget"
    case vertical = "CourseListWidget"

    var title: LocalizedStringKey {
        switch self {
        case .next: "下一节课"
        case .compact: "紧凑课表"
        case .today: "今日课程"
        case .doubleDays: "今明课表"
        case .vertical: "课程列表"
        }
    }

    var description: LocalizedStringKey {
        switch self {
        case .next: "查看当前或下一节课的时间、地点和教师。"
        case .compact: "查看今天剩余课程，结束后预览明天的安排。"
        case .today: "查看今天的完整课程名称和上课信息。"
        case .doubleDays: "并排查看今天和明天的课程。"
        case .vertical: "按时间顺序查看课程和上课信息。"
        }
    }

    var families: [WidgetFamily] {
        switch self {
        case .next, .compact: [.systemSmall]
        case .today, .doubleDays, .vertical: [.systemMedium, .systemLarge]
        }
    }
}

private struct ScheduleWidget: Widget {
    let layout: WidgetLayout

    init() {
        self.init(layout: .today)
    }

    init(layout: WidgetLayout) {
        self.layout = layout
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: layout.rawValue, provider: ScheduleProvider()) { entry in
            ScheduleWidgetView(entry: entry, layout: layout)
        }
        .configurationDisplayName(Text(layout.title))
        .description(Text(layout.description))
        .supportedFamilies(layout.families)
    }
}
