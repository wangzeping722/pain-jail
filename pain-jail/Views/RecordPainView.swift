import SwiftUI
import Charts

struct RecordPainView: View {
    @ObservedObject var viewModel: CounterViewModel

    var body: some View {
        TabView {
            recordTab
                .tabItem { Label("记录", systemImage: "plus.circle") }

            statsTab
                .tabItem { Label("统计", systemImage: "chart.line.uptrend.xyaxis") }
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
            Button("切换部位") {
                viewModel.leaveSelectedType()
            }
            .buttonStyle(.bordered)
        }
    }

    private var severityButtons: some View {
        HStack(spacing: 18) {
            severityButton(title: "微痛", color: .yellow, severity: .mild)
            severityButton(title: "疼痛", color: .red, severity: .pain)
            severityButton(title: "剧痛", color: Color(red: 0.55, green: 0, blue: 0), severity: .severe)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private func severityButton(title: String, color: Color, severity: PainSeverity) -> some View {
        Button {
            viewModel.recordOnce(severity: severity)
        } label: {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 94, height: 94)
                .background(Circle().fill(color))
                .contentShape(Circle())
        }
        .buttonStyle(CirclePressStyle())
    }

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
                        if pct >= 0.05 {
                            Text("\(Int((pct * 100).rounded()))%")
                                .font(.caption.bold())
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

private struct CirclePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.88 : 1.0)
            .brightness(configuration.isPressed ? -0.08 : 0)
            .animation(.spring(response: 0.2, dampingFraction: 0.5), value: configuration.isPressed)
    }
}
