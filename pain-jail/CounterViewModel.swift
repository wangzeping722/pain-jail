import Foundation

@MainActor
final class CounterViewModel: ObservableObject {
    @Published private(set) var painTypes: [PainType] = []
    @Published var selectedType: PainType?

    @Published var selectedRange: TimeRange = .days7
    @Published var customStartDate: Date = Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date()
    @Published var customEndDate: Date = Date()
    @Published private(set) var dailyStats: [DailyPainStat] = []
    @Published private(set) var todaySeverityStats: [TodaySeverityStat] = []

    private let typeRepository: PainTypeRepository
    private let recordRepository: PainRecordRepository

    init(
        typeRepository: PainTypeRepository,
        recordRepository: PainRecordRepository
    ) {
        self.typeRepository = typeRepository
        self.recordRepository = recordRepository
        loadTypes()
    }

    var canEnterMain: Bool {
        selectedType != nil
    }

    var builtInTypes: [PainType] {
        painTypes.filter(\.isBuiltin)
    }

    var customTypes: [PainType] {
        painTypes.filter { !$0.isBuiltin }
    }

    var chartInterval: DateInterval {
        let startDay = Calendar.current.startOfDay(for: customStartDate)
        let endDay = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: customEndDate)) ?? customEndDate
        let custom = DateInterval(start: min(startDay, endDay), end: max(startDay, endDay))
        return selectedRange.interval(now: Date(), customInterval: custom)
    }

    var xAxisStride: Int {
        switch selectedRange {
        case .days7:  return 1
        case .days30: return 5
        case .days90: return 15
        case .custom:
            let days = Int(chartInterval.duration / 86400)
            if days <= 7  { return 1 }
            if days <= 30 { return 5 }
            return 15
        }
    }

    func loadTypes() {
        do {
            painTypes = try typeRepository.fetchAllTypes()
            if let current = selectedType, !painTypes.contains(where: { $0.id == current.id }) {
                selectedType = nil
            }
            refreshStats()
        } catch {
            painTypes = []
            selectedType = nil
            dailyStats = []
        }
    }

    func addCustomType(name: String) {
        do {
            try typeRepository.addCustomType(name: name)
            loadTypes()
        } catch {
        }
    }

    func deleteCustomType(_ type: PainType) {
        guard !type.isBuiltin else { return }
        do {
            try typeRepository.deleteCustomType(id: type.id)
            loadTypes()
        } catch {
        }
    }

    func selectType(_ type: PainType) {
        selectedType = type
        refreshStats()
    }

    func leaveSelectedType() {
        selectedType = nil
        refreshStats()
    }

    func recordOnce(severity: PainSeverity) {
        guard let selectedType else { return }
        do {
            try recordRepository.addRecord(typeId: selectedType.id, severity: severity, occurredAt: Date())
            refreshStats()
        } catch {
        }
    }

    func refreshStats() {
        guard let selectedType else {
            dailyStats = []
            todaySeverityStats = []
            return
        }

        do {
            dailyStats = try recordRepository.fetchDailyStats(range: chartInterval, typeId: selectedType.id)
            todaySeverityStats = try recordRepository.fetchTodaySeverityStats(typeId: selectedType.id)
        } catch {
            dailyStats = []
            todaySeverityStats = []
        }
    }
}
