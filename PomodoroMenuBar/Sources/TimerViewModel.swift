import SwiftUI
import Combine

enum TimerMode: String, CaseIterable {
    case work = "专注"
    case shortBreak = "短休息"
    case longBreak = "长休息"

    var accentColor: Color {
        switch self {
        case .work:       return Color(red: 0.83, green: 0.27, blue: 0.15)
        case .shortBreak: return Color(red: 0.37, green: 0.68, blue: 0.48)
        case .longBreak:  return Color(red: 0.35, green: 0.62, blue: 0.83)
        }
    }

    var trackColor: Color { accentColor.opacity(0.15) }

    var glowColor: Color { accentColor.opacity(0.4) }

    var systemImage: String {
        switch self {
        case .work:       return "flame.fill"
        case .shortBreak: return "leaf.fill"
        case .longBreak:  return "drop.fill"
        }
    }
}

class TimerViewModel: ObservableObject {
    @Published var mode: TimerMode = .work
    @Published var timeLeft: TimeInterval = 25 * 60
    @Published var isRunning: Bool = false
    @Published var isCelebrating: Bool = false
    @Published var completedInCycle: Int = 0
    @Published var totalCompletedToday: Int = 0

    // 设置
    @Published var workDuration: Int = 25
    @Published var shortBreakDuration: Int = 5
    @Published var longBreakDuration: Int = 15
    @Published var longBreakInterval: Int = 4

    private var timer: Timer?
    private var endTime: Date?

    // MARK: - 计算属性

    var totalTime: TimeInterval { durationForMode(mode) }

    var progress: Double {
        guard totalTime > 0 else { return 0 }
        return 1 - (timeLeft / totalTime)
    }

    var formattedTime: String {
        let s = Int(ceil(max(0, timeLeft)))
        let m = s / 60
        let sec = s % 60
        return String(format: "%d:%02d", m, sec)
    }

    // MARK: - 初始化

    init() {
        loadSettings()
        loadStats()
        timeLeft = totalTime
    }

    // MARK: - 计时器控制

    func toggle() { isRunning ? pause() : start() }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        endTime = Date().addingTimeInterval(timeLeft)
        SoundManager.playClick()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func pause() {
        isRunning = false
        endTime = nil
        timer?.invalidate()
        timer = nil
    }

    func reset() {
        pause()
        timeLeft = totalTime
        SoundManager.playClick()
    }

    func skip() {
        pause()
        autoSwitch()
    }

    // MARK: - 内部逻辑

    private func tick() {
        guard let end = endTime else { return }
        let remaining = end.timeIntervalSinceNow
        if remaining <= 0 {
            timeLeft = 0
            pause()
            onComplete()
        } else {
            timeLeft = remaining
        }
    }

    private func onComplete() {
        isCelebrating = true
        SoundManager.playComplete(mode: mode)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self = self else { return }
            self.isCelebrating = false
            self.autoSwitch()
        }
    }

    func autoSwitch() {
        if mode == .work {
            completedInCycle += 1
            totalCompletedToday += 1
            saveStats()

            if completedInCycle >= longBreakInterval {
                switchMode(.longBreak)
                completedInCycle = 0
            } else {
                switchMode(.shortBreak)
            }
        } else {
            switchMode(.work)
        }
    }

    func switchMode(_ newMode: TimerMode) {
        withAnimation(.easeInOut(duration: 0.5)) {
            mode = newMode
        }
        pause()
        timeLeft = totalTime
    }

    private func durationForMode(_ m: TimerMode) -> TimeInterval {
        switch m {
        case .work:       return Double(workDuration) * 60
        case .shortBreak: return Double(shortBreakDuration) * 60
        case .longBreak:  return Double(longBreakDuration) * 60
        }
    }

    // MARK: - 持久化

    func saveSettings() {
        UserDefaults.standard.set(workDuration, forKey: "workDuration")
        UserDefaults.standard.set(shortBreakDuration, forKey: "shortBreakDuration")
        UserDefaults.standard.set(longBreakDuration, forKey: "longBreakDuration")
        UserDefaults.standard.set(longBreakInterval, forKey: "longBreakInterval")
        if !isRunning { timeLeft = totalTime }
    }

    private func loadSettings() {
        let ud = UserDefaults.standard
        workDuration = ud.object(forKey: "workDuration") as? Int ?? 25
        shortBreakDuration = ud.object(forKey: "shortBreakDuration") as? Int ?? 5
        longBreakDuration = ud.object(forKey: "longBreakDuration") as? Int ?? 15
        longBreakInterval = ud.object(forKey: "longBreakInterval") as? Int ?? 4
    }

    private func saveStats() {
        let ud = UserDefaults.standard
        ud.set(totalCompletedToday, forKey: "totalCompletedToday")
        ud.set(Date().toDateString(), forKey: "statsDate")
    }

    private func loadStats() {
        let ud = UserDefaults.standard
        let savedDate = ud.string(forKey: "statsDate")
        if savedDate == Date().toDateString() {
            totalCompletedToday = ud.integer(forKey: "totalCompletedToday")
        } else {
            totalCompletedToday = 0
        }
    }
}

// MARK: - Date 扩展

extension Date {
    func toDateString() -> String {
        DateFormatter.localizedString(from: self, dateStyle: .short, timeStyle: .none)
    }
}
