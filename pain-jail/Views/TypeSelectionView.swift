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
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        viewModel.deleteCustomType(type)
                    }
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
                    .transition(.scale(scale: 0.85).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.customTypes.map(\.id))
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
                .pressAction {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    viewModel.selectType(type)
                }

            if isCustom {
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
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
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    newTypeName = ""
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        viewModel.addCustomType(name: value)
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}

// MARK: - Press Effect

private struct PressableModifier: ViewModifier {
    @GestureState private var isPressed = false
    let action: () -> Void

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed ? 0.94 : 1.0)
            .brightness(isPressed ? -0.06 : 0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isPressed)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .updating($isPressed) { _, state, _ in state = true }
                    .onEnded { value in
                        if abs(value.translation.width) < 10 && abs(value.translation.height) < 10 {
                            action()
                        }
                    }
            )
    }
}

private extension View {
    func pressAction(_ action: @escaping () -> Void) -> some View {
        modifier(PressableModifier(action: action))
    }
}
