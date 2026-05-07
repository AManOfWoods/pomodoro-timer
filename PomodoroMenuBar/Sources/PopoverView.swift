import SwiftUI

struct PopoverView: View {
    @ObservedObject var vm: TimerViewModel

    var body: some View {
        VStack(spacing: 18) {
            header
            modeTabs
            timerDisplay
            controls
            tracker
            footer
        }
        .padding(20)
        .frame(width: 270)
    }

    // MARK: - 标题行

    private var header: some View {
        HStack(alignment: .lastTextBaseline) {
            Text("🍅 番茄钟")
                .font(.system(size: 18, weight: .bold, design: .serif))
            Spacer()
            Text("今日 \(vm.totalCompletedToday) 个")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(vm.mode.accentColor)
        }
    }

    // MARK: - 模式切换

    private var modeTabs: some View {
        HStack(spacing: 6) {
            ForEach(TimerMode.allCases, id: \.self) { m in
                Button(m.rawValue) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        vm.switchMode(m)
                    }
                }
                .font(.system(size: 13, weight: .medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(m == vm.mode ? vm.mode.accentColor : Color(nsColor: .controlBackgroundColor))
                .foregroundColor(m == vm.mode ? .white : .secondary)
                .clipShape(Capsule())
                .animation(.easeInOut(duration: 0.3), value: vm.mode)
            }
        }
    }

    // MARK: - 计时器圆环

    private var timerDisplay: some View {
        ZStack {
            // 背景轨道
            Circle()
                .stroke(vm.mode.trackColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))

            // 进度弧
            Circle()
                .trim(from: 0, to: vm.progress)
                .stroke(
                    vm.mode.accentColor,
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: vm.mode.glowColor, radius: 8, y: 0)
                .animation(.linear(duration: 0.1), value: vm.progress)

            // 中心内容
            VStack(spacing: 4) {
                if vm.isCelebrating {
                    celebrationContent
                        .transition(.scale.combined(with: .opacity))
                } else {
                    normalContent
                }
            }
        }
        .frame(width: 180, height: 180)
        .onTapGesture { vm.toggle() }
        .animation(.easeInOut(duration: 0.3), value: vm.isCelebrating)
    }

    private var normalContent: some View {
        VStack(spacing: 4) {
            Text(vm.formattedTime)
                .font(.system(size: 44, weight: .thin, design: .serif))
                .monospacedDigit()
                .contentTransition(.numericText())

            Text(vm.mode.rawValue)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.secondary)

            Image(systemName: vm.mode.systemImage)
                .font(.system(size: 14))
                .foregroundColor(vm.mode.accentColor.opacity(0.7))
        }
    }

    private var celebrationContent: some View {
        VStack(spacing: 6) {
            Text("🍅")
                .font(.system(size: 50))

            Text(vm.mode == .work ? "专注完成！" : "休息结束！")
                .font(.system(size: 14, weight: .semibold, design: .serif))
                .foregroundColor(vm.mode.accentColor)
        }
    }

    // MARK: - 控制按钮

    private var controls: some View {
        HStack(spacing: 10) {
            // 开始/暂停
            Button {
                vm.toggle()
            } label: {
                Label(
                    vm.isRunning ? "暂停" : startLabel,
                    systemImage: vm.isRunning ? "pause.fill" : "play.fill"
                )
                .font(.system(size: 13, weight: .semibold))
            }
            .buttonStyle(.borderedProminent)
            .tint(vm.mode.accentColor)
            .controlSize(.regular)

            // 重置
            Button {
                vm.reset()
            } label: {
                Label("重置", systemImage: "arrow.counterclockwise")
                    .font(.system(size: 12, weight: .medium))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

            // 跳过
            Button {
                vm.skip()
            } label: {
                Label("跳过", systemImage: "forward.fill")
                    .font(.system(size: 12, weight: .medium))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
    }

    private var startLabel: String {
        vm.mode == .work ? "开始专注" : "开始休息"
    }

    // MARK: - 周期追踪

    private var tracker: some View {
        HStack(spacing: 8) {
            ForEach(0..<vm.longBreakInterval, id: \.self) { i in
                Circle()
                    .fill(i < vm.completedInCycle ? vm.mode.accentColor : Color.clear)
                    .stroke(
                        i < vm.completedInCycle
                            ? vm.mode.accentColor
                            : Color.primary.opacity(0.15),
                        lineWidth: 1.5
                    )
                    .frame(width: 12, height: 12)
                    .overlay {
                        if i == vm.completedInCycle && vm.mode == .work {
                            Circle()
                                .fill(vm.mode.accentColor.opacity(0.3))
                                .frame(width: 12, height: 12)
                                .pulse()
                        }
                    }
            }
        }
    }

    // MARK: - 底部

    private var footer: some View {
        HStack {
            Text("已完成 \(vm.totalCompletedToday) 个番茄")
                .font(.system(size: 11))
                .foregroundColor(.tertiary)

            Spacer()

            Button {
                NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - 脉冲动画修饰符

struct PulseModifier: ViewModifier {
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .opacity(isPulsing ? 0.3 : 0.8)
            .scaleEffect(isPulsing ? 1.0 : 1.2)
            .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: isPulsing)
            .onAppear { isPulsing = true }
    }
}

extension View {
    func pulse() -> some View {
        modifier(PulseModifier())
    }
}
