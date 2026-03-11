import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel: CounterViewModel

    init() {
        let dbQueue = DatabaseManager.shared.dbQueue
        _viewModel = StateObject(
            wrappedValue: CounterViewModel(
                typeRepository: PainTypeRepository(dbQueue: dbQueue),
                recordRepository: PainRecordRepository(dbQueue: dbQueue)
            )
        )
    }

    var body: some View {
        Group {
            if viewModel.selectedType == nil {
                TypeSelectionView(viewModel: viewModel)
            } else {
                RecordPainView(viewModel: viewModel)
            }
        }
        .onChange(of: viewModel.selectedRange) { _, _ in
            viewModel.refreshStats()
        }
        .onChange(of: viewModel.customStartDate) { _, _ in
            if viewModel.selectedRange == .custom {
                viewModel.refreshStats()
            }
        }
        .onChange(of: viewModel.customEndDate) { _, _ in
            if viewModel.selectedRange == .custom {
                viewModel.refreshStats()
            }
        }
        .onChange(of: viewModel.selectedType?.id) { _, _ in
            viewModel.refreshStats()
        }
    }
}

#Preview {
    ContentView()
}
