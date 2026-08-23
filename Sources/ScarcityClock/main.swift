import AppKit
import SwiftUI

@MainActor
final class CountdownModel: ObservableObject {
    enum Target: String, CaseIterable, Identifiable {
        case life = "Life expectancy"
        case year = "End of year"
        case month = "End of month"
        case day = "End of today"
        case birthday = "Next birthday"
        case custom = "Custom"

        var id: Self { self }
    }

    enum RepeatRule: String, CaseIterable, Identifiable {
        case never = "Never"
        case daily = "Daily"
        case weekly = "Weekly"
        case monthly = "Monthly"
        case yearly = "Yearly"

        var id: Self { self }
    }

    private let defaults = UserDefaults.standard
    private var loading = true

    var onChange: (() -> Void)?

    @Published var target: Target = .custom { didSet { changed() } }
    @Published var birthDate = Date(timeIntervalSince1970: 946_684_800) { didSet { changed() } }
    @Published var lifespan = 85 { didSet { changed() } }
    @Published var endTime = Calendar.current.date(from: DateComponents(hour: 23, minute: 59))! { didSet { changed() } }
    @Published var customDate = Date().addingTimeInterval(31_536_000) { didSet { changed() } }
    @Published var repeatRule: RepeatRule = .never { didSet { changed() } }

    init() {
        load()
        loading = false
    }

    var displayText: String {
        "\(max(0, Int64(nextDate.timeIntervalSinceNow.rounded(.down))))s"
    }

    func reset() {
        ["target", "birthDate", "lifespan", "endTime", "customDate", "repeatRule"]
            .forEach { defaults.removeObject(forKey: $0) }

        loading = true
        target = .custom
        birthDate = Date(timeIntervalSince1970: 946_684_800)
        lifespan = 85
        endTime = Calendar.current.date(from: DateComponents(hour: 23, minute: 59))!
        customDate = Date().addingTimeInterval(31_536_000)
        repeatRule = .never
        loading = false

        onChange?()
    }

    private var nextDate: Date {
        let calendar = Calendar.current
        let now = Date()

        switch target {
        case .life:
            return calendar.date(
                byAdding: .year,
                value: lifespan,
                to: birthDate
            ) ?? now

        case .year:
            return calendar.date(
                from: DateComponents(
                    year: calendar.component(.year, from: now) + 1,
                    month: 1,
                    day: 1
                )
            ) ?? now

        case .month:
            let start = calendar.date(
                from: calendar.dateComponents([.year, .month], from: now)
            ) ?? now

            return calendar.date(
                byAdding: .month,
                value: 1,
                to: start
            ) ?? now

        case .day:
            let time = calendar.dateComponents([.hour, .minute], from: endTime)

            var date = calendar.date(
                bySettingHour: time.hour ?? 23,
                minute: time.minute ?? 59,
                second: 59,
                of: now
            ) ?? now

            if date <= now {
                date = calendar.date(
                    byAdding: .day,
                    value: 1,
                    to: date
                ) ?? now
            }

            return date

        case .birthday:
            let birth = calendar.dateComponents([.month, .day], from: birthDate)
            let year = calendar.component(.year, from: now)

            let date = calendar.date(
                from: DateComponents(
                    year: year,
                    month: birth.month,
                    day: birth.day
                )
            ) ?? now

            return date > now
                ? date
                : calendar.date(byAdding: .year, value: 1, to: date) ?? now

        case .custom:
            return nextCustomDate(after: now)
        }
    }

    private func nextCustomDate(after now: Date) -> Date {
        guard repeatRule != .never, customDate <= now else {
            return customDate
        }

        let calendar = Calendar.current

        let component: Calendar.Component = switch repeatRule {
        case .never: .day
        case .daily: .day
        case .weekly: .weekOfYear
        case .monthly: .month
        case .yearly: .year
        }

        var date = customDate

        while date <= now {
            guard let next = calendar.date(
                byAdding: component,
                value: 1,
                to: date
            ) else {
                return now
            }

            date = next
        }

        return date
    }

    private func changed() {
        guard !loading else { return }

        defaults.set(target.rawValue, forKey: "target")
        defaults.set(birthDate, forKey: "birthDate")
        defaults.set(lifespan, forKey: "lifespan")
        defaults.set(endTime, forKey: "endTime")
        defaults.set(customDate, forKey: "customDate")
        defaults.set(repeatRule.rawValue, forKey: "repeatRule")

        onChange?()
    }

    private func load() {
        if let raw = defaults.string(forKey: "target"),
           let value = Target(rawValue: raw) {
            target = value
        }

        if let value = defaults.object(forKey: "birthDate") as? Date {
            birthDate = value
        }

        if defaults.object(forKey: "lifespan") != nil {
            lifespan = defaults.integer(forKey: "lifespan")
        }

        if let value = defaults.object(forKey: "endTime") as? Date {
            endTime = value
        }

        if let value = defaults.object(forKey: "customDate") as? Date {
            customDate = value
        }

        if let raw = defaults.string(forKey: "repeatRule"),
           let value = RepeatRule(rawValue: raw) {
            repeatRule = value
        }
    }
}

struct SettingsView: View {
    @ObservedObject var model: CountdownModel

    var body: some View {
        Form {
            Picker("Target", selection: $model.target) {
                ForEach(CountdownModel.Target.allCases) {
                    Text($0.rawValue).tag($0)
                }
            }

            if model.target == .life || model.target == .birthday {
                DatePicker(
                    "Birth date",
                    selection: $model.birthDate,
                    displayedComponents: .date
                )
            }

            if model.target == .life {
                TextField(
                    "Lifespan",
                    value: $model.lifespan,
                    format: .number
                )
            }

            if model.target == .day {
                DatePicker(
                    "End time",
                    selection: $model.endTime,
                    displayedComponents: .hourAndMinute
                )
            }

            if model.target == .custom {
                DatePicker(
                    "Date",
                    selection: $model.customDate,
                    displayedComponents: .date
                )

                DatePicker(
                    "Time",
                    selection: $model.customDate,
                    displayedComponents: .hourAndMinute
                )

                Picker("Repeat", selection: $model.repeatRule) {
                    ForEach(CountdownModel.RepeatRule.allCases) {
                        Text($0.rawValue).tag($0)
                    }
                }
            }

            Divider()

            Button("Reset Settings…", role: .destructive) {
                // unchanged
            }

            Button("Quit ScarcityClock") {
                NSApp.terminate(nil)
            }
        }
        .padding()
        .frame(width: 320)
        .fixedSize(horizontal: false, vertical: true)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = CountdownModel()
    private let statusItem = NSStatusBar.system.statusItem(
        withLength: NSStatusItem.variableLength
    )
    private let popover = NSPopover()
    private var timer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        guard let button = statusItem.button else { return }

        button.title = model.displayText
        button.target = self
        button.action = #selector(togglePopover)

        popover.behavior = .transient
        popover.contentViewController = NSHostingController(
            rootView: SettingsView(model: model)
        )

        model.onChange = { [weak self] in
            self?.updateStatusItem()
        }

        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateStatusItem()
            }
        }

        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func updateStatusItem() {
        statusItem.button?.title = model.displayText
    }

    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(
                relativeTo: button.bounds,
                of: button,
                preferredEdge: .minY
            )
        }
    }
}

@main
struct ScarcityClockApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self)
    var delegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
