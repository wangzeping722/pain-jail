import SwiftUI
import Charts

struct RecordPainView: View {
    @ObservedObject var viewModel: CounterViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                severityButtons
                statsControls
                chartSection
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
        }
        .buttonStyle(.plain)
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

    private var chartSection: some View {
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
                .chartYScale(domain: 1...3)
                .frame(height: 260)
            }
        }
    }
}
