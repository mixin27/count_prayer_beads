import SwiftUI
import WidgetKit

/// App Group shared with the app (lib/features/widgets/widget_sync.dart).
private let appGroup = "group.dev.mixin27.beads"
private let storageKey = "beads_snapshot"

// MARK: - Data

/// What the app last published (lib/features/widgets/domain/widget_snapshot.dart).
/// The app is the only writer; the widget only reads it.
struct BeadsSnapshot: Decodable {
    struct Routine: Decodable {
        let step: Int
        let of: Int
        let stepLabel: String
    }

    let counterId: Int
    let name: String
    let count: Int
    let target: Int
    let rounds: Int
    let today: Int
    let day: String
    let streak: Int
    let lastDay: String?
    let routine: Routine?

    var progress: Double {
        target > 0 ? min(Double(count) / Double(target), 1) : 0
    }

    static func load() -> BeadsSnapshot? {
        guard let json = UserDefaults(suiteName: appGroup)?.string(forKey: storageKey),
              let data = json.data(using: .utf8)
        else { return nil }
        return try? JSONDecoder().decode(BeadsSnapshot.self, from: data)
    }

    static let sample = BeadsSnapshot(
        counterId: 0, name: "Morning", count: 21, target: 33, rounds: 2,
        today: 132, day: "", streak: 12, lastDay: nil, routine: nil
    )
}

/// The snapshot as it should read on [date]: today's total resets after
/// midnight, and a streak survives only while its last day is today or
/// yesterday.
struct DayValues {
    let today: Int
    let streak: Int

    init(_ s: BeadsSnapshot, on date: Date) {
        let todayKey = DayKey.of(date)
        let yesterdayKey = DayKey.of(Calendar.current.date(byAdding: .day, value: -1, to: date)!)
        today = s.day == todayKey ? s.today : 0
        streak = (s.lastDay == todayKey || s.lastDay == yesterdayKey) ? s.streak : 0
    }
}

enum DayKey {
    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func of(_ date: Date) -> String { formatter.string(from: date) }
}

// MARK: - Timeline

struct BeadsEntry: TimelineEntry {
    let date: Date
    let snapshot: BeadsSnapshot?
}

struct BeadsProvider: TimelineProvider {
    func placeholder(in context: Context) -> BeadsEntry {
        BeadsEntry(date: .now, snapshot: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (BeadsEntry) -> Void) {
        let s = context.isPreview ? (BeadsSnapshot.load() ?? .sample) : BeadsSnapshot.load()
        completion(BeadsEntry(date: .now, snapshot: s))
    }

    /// Now, and again at the next midnight so the day's numbers roll over
    /// without the app running. The app reloads the timeline when it changes.
    func getTimeline(in context: Context, completion: @escaping (Timeline<BeadsEntry>) -> Void) {
        let s = BeadsSnapshot.load()
        let now = Date.now
        let midnight = Calendar.current.startOfDay(
            for: Calendar.current.date(byAdding: .day, value: 1, to: now)!
        )
        completion(Timeline(
            entries: [BeadsEntry(date: now, snapshot: s), BeadsEntry(date: midnight, snapshot: s)],
            policy: .atEnd
        ))
    }
}

// MARK: - Views

enum WidgetText {
    static let empty = "Open Beads to start counting"
    static func of(_ target: Int) -> String { "of \(target)" }
    static func today(_ n: Int) -> String { "Today \(n)" }
    static func streak(_ n: Int) -> String { "\(n)-day streak" }
    static func step(_ step: Int, _ of: Int) -> String { "Step \(step) of \(of)" }
    static func rounds(_ n: Int) -> String { n == 1 ? "1 round" : "\(n) rounds" }
    static func inline(_ s: BeadsSnapshot) -> String {
        s.target > 0 ? "\(s.name) · \(s.count) of \(s.target)" : "\(s.name) · \(s.count)"
    }
}

struct Ring: View {
    let snapshot: BeadsSnapshot
    let lineWidth: CGFloat
    let countSize: CGFloat

    var body: some View {
        ZStack {
            Circle().stroke(CalmColors.surfaceRaised, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: snapshot.progress)
                .stroke(CalmColors.accent, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(snapshot.count)")
                    .font(.system(size: countSize, weight: .light))
                    .monospacedDigit()
                    .foregroundStyle(CalmColors.textPrimary)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                if snapshot.target > 0 {
                    Text(WidgetText.of(snapshot.target))
                        .font(.system(size: 11))
                        .foregroundStyle(CalmColors.textMuted)
                }
            }
            .padding(lineWidth * 2)
        }
    }
}

struct BeadsWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: BeadsEntry

    var body: some View {
        content
            .widgetURL(url)
    }

    private var url: URL? {
        guard let s = entry.snapshot else { return URL(string: "beads://counter?homeWidget") }
        return URL(string: "beads://counter?id=\(s.counterId)&homeWidget")
    }

    @ViewBuilder
    private var content: some View {
        if let s = entry.snapshot {
            let day = DayValues(s, on: entry.date)
            switch family {
            case .accessoryCircular:
                Gauge(value: s.progress) {
                    EmptyView()
                } currentValueLabel: {
                    Text("\(s.count)").monospacedDigit()
                }
                .gaugeStyle(.accessoryCircularCapacity)
                .containerBackground(for: .widget) { AccessoryWidgetBackground() }
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 0) {
                    Text(s.name).font(.headline).lineLimit(1)
                    Text(s.target > 0 ? "\(s.count) \(WidgetText.of(s.target))" : "\(s.count)")
                        .monospacedDigit()
                    Text(WidgetText.today(day.today)).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .containerBackground(for: .widget) { Color.clear }
            case .accessoryInline:
                Text(WidgetText.inline(s))
                    .containerBackground(for: .widget) { Color.clear }
            case .systemMedium:
                HStack(spacing: 16) {
                    Ring(snapshot: s, lineWidth: 7, countSize: 30)
                        .frame(width: 104, height: 104)
                    details(s, day)
                    Spacer(minLength: 0)
                }
                .containerBackground(CalmColors.surface, for: .widget)
            default:
                VStack(spacing: 6) {
                    Ring(snapshot: s, lineWidth: 6, countSize: 26)
                        .frame(width: 92, height: 92)
                    Text(s.name)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(CalmColors.textSecondary)
                        .lineLimit(1)
                }
                .containerBackground(CalmColors.surface, for: .widget)
            }
        } else {
            Text(WidgetText.empty)
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
                .foregroundStyle(CalmColors.textSecondary)
                .containerBackground(CalmColors.surface, for: .widget)
        }
    }

    private func details(_ s: BeadsSnapshot, _ day: DayValues) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(s.name)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(CalmColors.textSecondary)
                .lineLimit(1)
            if let r = s.routine {
                Text(WidgetText.step(r.step, r.of))
                    .font(.system(size: 12))
                    .foregroundStyle(CalmColors.textMuted)
            } else if s.rounds > 0 {
                Text(WidgetText.rounds(s.rounds))
                    .font(.system(size: 12))
                    .foregroundStyle(CalmColors.textMuted)
            }
            Spacer().frame(height: 8)
            Text(WidgetText.today(day.today))
                .font(.system(size: 15))
                .monospacedDigit()
                .foregroundStyle(CalmColors.textPrimary)
            if day.streak > 0 {
                Text(WidgetText.streak(day.streak))
                    .font(.system(size: 12))
                    .foregroundStyle(CalmColors.textMuted)
            }
        }
    }
}

// MARK: - Widget

struct BeadsWidget: Widget {
    /// The app reloads this kind (kIosWidgetKind in widget_sync.dart).
    let kind = "BeadsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BeadsProvider()) { entry in
            BeadsWidgetView(entry: entry)
        }
        .configurationDisplayName("Beads")
        .description("Your counter, today's total and your streak")
        .supportedFamilies([
            .systemSmall, .systemMedium,
            .accessoryCircular, .accessoryRectangular, .accessoryInline,
        ])
    }
}

@main
struct BeadsWidgetBundle: WidgetBundle {
    var body: some Widget {
        BeadsWidget()
    }
}
