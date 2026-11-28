import SwiftUI

struct VesselEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: VesselDraft
    let title: String
    var editsDimensions = true
    let onSave: (Vessel) -> Void

    init(vessel: Vessel, title: String, editsDimensions: Bool = true,
         onSave: @escaping (Vessel) -> Void) {
        _draft = State(initialValue: VesselDraft(vessel))
        self.title = title
        self.editsDimensions = editsDimensions
        self.onSave = onSave
    }
    var body: some View {
        NavigationStack {
            Form {
                Section("용기 이름") {
                    TextField("예: 유리 머그컵", text: $draft.name)
                }
                if editsDimensions {
                    Section("내부 치수 · cm") {
                        Picker("용기 모양", selection: $draft.shape) {
                            ForEach(VesselShape.allCases) { Text($0.title).tag($0) }
                        }
                        field("가로", text: $draft.width)
                        field("세로", text: $draft.depth)
                        field("높이", text: $draft.height)
                    }
                    Section {
                        Text("손잡이와 유리 두께를 제외한 내부 치수를 입력해주세요. 단면이 일정한 용기만 계산할 수 있어요.")
                    }
                }
                Section {
                    LabeledContent("예상 용량", value: draft.vessel.map { "\($0.capacity.mlText) ml" } ?? "유효한 치수를 입력해주세요")
                }
            }
            .font(Theme.font(15)).scrollContentBackground(.hidden).background(Theme.cream)
            .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장", systemImage: "checkmark") {
                        if var vessel = draft.vessel {
                            if editsDimensions { vessel.isExample = false }
                            onSave(vessel); dismiss()
                        }
                    }
                    .labelStyle(.iconOnly).buttonStyle(.borderedProminent)
                    .disabled(draft.vessel == nil || draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .tint(Theme.sage)
        }
    }
    private func field(_ label: String, text: Binding<String>) -> some View {
        HStack {
            Text(label)
            Spacer()
            TextField(label, text: text).multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
            Text("cm").foregroundStyle(Theme.muted)
        }
    }
}

struct VolumeEntrySheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    let title: String
    let upperLimit: Double
    var allowZero = true
    let onSave: (Double) -> Void

    init(title: String, value: Double, upperLimit: Double, allowZero: Bool = true,
         onSave: @escaping (Double) -> Void) {
        self.title = title
        self.upperLimit = upperLimit
        self.allowZero = allowZero
        self.onSave = onSave
        _text = State(initialValue: value.mlText)
    }
    private var number: Double? {
        guard let value = VesselDraft.number(text), value.isFinite,
              value >= 0, (allowZero || value > 0), value <= upperLimit else { return nil }
        return value
    }
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        TextField("용량", text: $text).keyboardType(.decimalPad)
                            .accessibilityIdentifier("volumeEntry")
                        Text("ml").foregroundStyle(Theme.muted)
                    }
                } footer: {
                    Text("\(allowZero ? "0" : "0 초과") ~ \(upperLimit.mlText) ml 범위로 입력해주세요.")
                }
            }
            .font(Theme.font(17)).scrollContentBackground(.hidden).background(Theme.cream)
            .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("적용", systemImage: "checkmark") {
                        if let number { onSave(number); dismiss() }
                    }.labelStyle(.iconOnly).buttonStyle(.borderedProminent).disabled(number == nil)
                }
            }
            .tint(Theme.sage)
        }
        .presentationDetents([.medium])
    }
}
