import AppKit

enum SoundManager {
    static func playComplete(mode: TimerMode) {
        switch mode {
        case .work:
            // 专注完成：清脆提示
            NSSound(named: "Glass")?.play()
        case .shortBreak, .longBreak:
            // 休息结束：柔和提示
            NSSound(named: "Blow")?.play()
        }
    }

    static func playClick() {
        NSSound(named: "Tink")?.play()
    }
}
