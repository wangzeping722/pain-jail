import SwiftUI

struct TypeSelectionView: View {
    @ObservedObject var viewModel: CounterViewModel
    @State private var newTypeName = ""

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
    }

    private var typeGrid: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
            ForEach(viewModel.builtInTypes) { type in
                typeButton(type: type, isCustom: false)
            }

            ForEach(viewModel.customTypes) { type in
                typeButton(type: type, isCustom: true)
            }
        }
    }

    private func typeButton(type: PainType, isCustom: Bool) -> some View {
        Button {
            viewModel.selectType(type)
        } label: {
            HStack(spacing: 8) {
                Text(type.name)
                    .lineLimit(1)
                    .font(.body.weight(.medium))

                if isCustom {
                    Button(role: .destructive) {
                        viewModel.deleteCustomType(type)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.caption)
                    }
                    .buttonStyle(.plain)
                }
            }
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
        }
        .buttonStyle(.plain)
    }

    private var addTypeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("新增自定义部位")
                .font(.headline)

            HStack {
                TextField("例如：肩膀", text: $newTypeName)
                    .textFieldStyle(.roundedBorder)

                Button("添加") {
                    let value = newTypeName
                    newTypeName = ""
                    viewModel.addCustomType(name: value)
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}
