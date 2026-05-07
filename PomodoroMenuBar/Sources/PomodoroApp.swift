import SwiftUI

@main
struct PomodoroApp: App {
    @StateObject var vm = TimerViewModel()

    var body: some Scene {
        MenuBarExtra {
            PopoverView(vm: vm)
        } label: {
            if vm.isRunning {
                Label(vm.formattedTime, systemImage: "clock.fill")
            } else {
                Label("番茄钟", systemImage: "clock.fill")
            }
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(vm: vm)
        }
    }
}
