import SwiftUI
import Charts

struct RecordPainView: View {
    @ObservedObject var viewModel: CounterViewModel

    @State private var toastSeverity: PainSeverity? = nil
    @State private var toastId = UUID()

    var body: some View {
        TabView {
            recordTab
                .tabItem { Label("记录", systemImage: "plus.circle") }

            statsTab
                .tabItem { Label("统计", systemImage: "chart.line.uptrend.xyaxis") }
        }
        // 浮动 +1 提示，放在 TabView 层保证不被 ScrollView 裁剪
        .overlay(alignment: .bottom) {
            toastOverlay
                .padding(.bottom, 32)
        }
    }

    // MARK: - 记录 Tab

    private var recordTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                severityButtons
                todayPieChartSection
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("当前部位")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(viewModel.selectedType?.name ?? "")
                    .font(.title2.bold())
            }
            Spacer()
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                viewModel.leaveSelectedType()
            } label: {
                Text("切换部位")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.tint)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.accentColor.opacity(0.6), lineWidth: 1.2)
                    )
            }
            .buttonStyle(PressButtonStyle())
        }
    }

    private var severityButtons: some View {
        HStack(spacing: 18) {
            SeverityButtonView(title: "微痛", color: .yellow, severity: .mild) {
                viewModel.recordOnce(severity: .mild)
                triggerToast(.mild)
            }
            SeverityButtonView(title: "疼痛", color: .red, severity: .pain) {
                viewModel.recordOnce(severity: .pain)
                triggerToast(.pain)
            }
            SeverityButtonView(title: "剧痛", color: Color(red: 0.55, green: 0, blue: 0), severity: .severe) {
                viewModel.recordOnce(severity: .severe)
                triggerToast(.severe)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    // MARK: - Toast

    private func severityDisplay(_ severity: PainSeverity) -> (title: String, color: Color) {
        switch severity {
        case .mild:   return ("微痛", .yellow)
        case .pain:   return ("疼痛", .red)
        case .severe: return ("剧痛", Color(red: 0.55, green: 0, blue: 0))
        }
    }

    private func triggerToast(_ severity: PainSeverity) {
        let id = UUID()
        toastId = id
        withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
            toastSeverity = severity
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            guard toastId == id else { return }
            withAnimation(.easeOut(duration: 0.3)) {
                toastSeverity = nil
            }
        }
    }

    @ViewBuilder
    private var toastOverlay: some View {
        if let severity = toastSeverity {
            let info = severityDisplay(severity)
            Text("\(info.title)  +1")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(info.color)
                        .shadow(color: info.color.opacity(0.4), radius: 16, y: 6)
                )
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.6).combined(with: .opacity),
                    removal: .scale(scale: 0.85).combined(with: .opacity)
                ))
        }
    }

    // MARK: - 饼图

    private var todayPieChartSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("今日疼痛分布")
                .font(.headline)

            if viewModel.todaySeverityStats.isEmpty {
                ContentUnavailableView("今日暂无记录", systemImage: "chart.pie")
                    .frame(height: 160)
            } else {
                let total = viewModel.todaySeverityStats.reduce(0) { $0 + $1.count }
                Chart(viewModel.todaySeverityStats) { item in
                    SectorMark(
                        angle: .value("次数", item.count),
                        innerRadius: .ratio(0.5),
                        angularInset: 2
                    )
                    .foregroundStyle(by: .value("程度", item.severity.title))
                    .cornerRadius(4)
                    .annotation(position: .overlay) {
                        let pct = total > 0 ? Double(item.count) / Double(total) : 0
                        if pct >= 0.08 {
                            VStack(spacing: 2) {
                                Text("\(Int((pct * 100).rounded()))%")
                                    .font(.caption.bold())
                                Text("\(item.count)次")
                                    .font(.caption2)
                            }
                            .foregroundStyle(.white)
                        }
                    }
                }
                .chartForegroundStyleScale([
                    PainSeverity.mild.title: Color.yellow,
                    PainSeverity.pain.title: Color.red,
                    PainSeverity.severe.title: Color(red: 0.55, green: 0, blue: 0)
                ])
                .frame(height: 220)
            }
        }
    }

    // MARK: - 统计 Tab

    private var statsTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                statsControls
                lineChartSection
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }

    private var statsControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("统计范围")
                .font(.headline)
            Picker("范围", selection: $viewModel.selectedRange) {
                ForEach(TimeRange.allCases) { range in
                    Text(range.title).tag(range)
                }
            }
            .pickerStyle(.segmented)

            if viewModel.selectedRange == .custom {
                DatePicker("开始", selection: $viewModel.customStartDate, displayedComponents: .date)
                DatePicker("结束", selection: $viewModel.customEndDate, displayedComponents: .date)
            }
        }
    }

    private var lineChartSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("按日平均疼痛程度")
                .font(.headline)

            if viewModel.dailyStats.isEmpty {
                ContentUnavailableView("该范围暂无记录", systemImage: "chart.line.uptrend.xyaxis")
            } else {
                Chart(viewModel.dailyStats) { item in
                    LineMark(
                        x: .value("日期", item.date),
                        y: .value("平均程度", item.averageSeverity)
                    )
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("日期", item.date),
                        y: .value("平均程度", item.averageSeverity)
                    )
                    .annotation(position: .top) {
                        Text("\(item.count)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .chartXScale(domain: viewModel.chartInterval.start...viewModel.chartInterval.end)
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: viewModel.xAxisStride)) { _ in
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel(format: .dateTime
                            .year(.defaultDigits)
                            .month(.defaultDigits)
                            .day(.defaultDigits)
                            .locale(Locale(identifier: "zh_CN")))
                    }
                }
                .chartYScale(domain: 1...3)
                .frame(height: 260)
            }
        }
    }
}

// MARK: - 疼痛按钮（独立 View，防父级重绘打断动画）

private struct SeverityButtonView: View {
    let title: String
    let color: Color
    let severity: PainSeverity
    let action: () -> Void

    @GestureState private var isPressed = false
    @State private var rippleActive = false

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(.white)
            .frame(width: 94, height: 94)
            .background(Circle().fill(color))
            // 按压缩放
            .scaleEffect(isPressed ? 0.88 : 1.0)
            .brightness(isPressed ? -0.08 : 0)
            .animation(.spring(response: 0.2, dampingFraction: 0.5), value: isPressed)
            // 涟漪扩散圆环
            .overlay(
                Circle()
                    .stroke(color.opacity(0.55), lineWidth: 2.5)
                    .scaleEffect(rippleActive ? 1.5 : 1.0)
                    .opacity(rippleActive ? 0 : 1)
                    .animation(rippleActive ? .easeOut(duration: 0.45) : .none, value: rippleActive)
            )
            // 手势挂在透明 Circle 上，命中区域精确为圆形
            // contentShape 必须加，Color.clear 默认不接收触摸
            .overlay(
                Circle()
                    .fill(Color.clear)
                    .contentShape(Circle())
                    .simultaneousGesture(
                        DragGesture(minimumDistance: 0)
                            .updating($isPressed) { _, state, _ in state = true }
                            .onEnded { _ in
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                rippleActive = false
                                DispatchQueue.main.async {
                                    rippleActive = true
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                        rippleActive = false
                                    }
                                }
                                action()
                            }
                    )
            )
    }
}

// MARK: - Button Style

private struct PressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.90 : 1.0)
            .brightness(configuration.isPressed ? -0.08 : 0)
            .animation(.spring(response: 0.2, dampingFraction: 0.5), value: configuration.isPressed)
    }
}
