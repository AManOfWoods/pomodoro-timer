import SwiftUI

struct SettingsView: View {
    @ObservedObject var vm: TimerViewModel

    var body: some View {
        Form {
            Section("时长设置") {
                Stepper("专注时长：\(vm.workDuration) 分钟", value: $vm.workDuration, in: 1...90)
                Stepper("短休息：\(vm.shortBreakDuration) 分钟", value: $vm.shortBreakDuration, in: 1...30)
                Stepper("长休息：\(vm.longBreakDuration) 分钟", value: $vm.longBreakDuration, in: 1...60)
                Stepper("长休息间隔：每 \(vm.longBreakInterval) 个番茄", value: $vm.longBreakInterval, in: 1...10)
            }

            Section {
                Button("恢复默认设置") {
                    vm.workDuration = 25
                    vm.shortBreakDuration = 5
                    vm.longBreakDuration = 15
                    vm.longBreakInterval = 4
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 360, height: 260)
        .onDisappear {
            vm.saveSettings()
        }
    }
}
