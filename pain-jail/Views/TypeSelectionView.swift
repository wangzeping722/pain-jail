import SwiftUI

struct TypeSelectionView: View {
    @ObservedObject var viewModel: CounterViewModel
    @State private var newTypeName = ""
    @State private var typeToDelete: PainType?

    private let columns = [
        GridItem(.adaptive(minimum: 96), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("选择疼痛部位")
                    .font(.largeTitle.bold())

                typeGrid

                addTypeSection
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .confirmationDialog(
            "确认删除「\(typeToDelete?.name ?? "")」？",
            isPresented: Binding(get: { typeToDelete != nil }, set: { if !$0 { typeToDelete = nil } }),
            titleVisibility: .visible
        ) {
            Button("删除", role: .destructive) {
                if let type = typeToDelete {
                    viewModel.deleteCustomType(type)
                }
                typeToDelete = nil
            }
            Button("取消", role: .cancel) {
                typeToDelete = nil
            }
        }
    }

    private var typeGrid: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
            ForEach(viewModel.builtInTypes) { type in
                typeCard(type: type, isCustom: false)
            }
            ForEach(viewModel.customTypes) { type in
                typeCard(type: type, isCustom: true)
            }
        }
    }

    private func typeCard(type: PainType, isCustom: Bool) -> some View {
        ZStack(alignment: .topTrailing) {
            Text(type.name)
                .lineLimit(1)
                .font(.body.weight(.medium))
                .foregroundStyle(.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(.secondarySystemBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color(.separator), lineWidth: 0.5)
                )
                .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .onTapGesture {
                    viewModel.selectType(type)
                }

            if isCustom {
                Button {
                    typeToDelete = type
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.red.opacity(0.8))
                        .padding(6)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var addTypeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("新增自定义部位")
                .font(.headline)

            HStack {
                TextField("例如：肩膀", text: $newTypeName)
                    .textFieldStyle(.roundedBorder)

                Button("添加") {
                    let value = newTypeName.trimmingCharacters(in: .whitespaces)
                    guard !value.isEmpty else { return }
                    newTypeName = ""
                    viewModel.addCustomType(name: value)
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}
