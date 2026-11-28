import SwiftUI

struct ManualMeasurementView: View {
    var onUse: (Vessel) -> Void
    @State private var draft = VesselDraft()
    @State private var activeAxis: DimensionAxis = .height
    @State private var showCamera = false
    @FocusState private var focusedAxis: DimensionAxis?

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    ForEach(DimensionAxis.allCases) { axis in
                        Button {
                            activeAxis = axis
                            focusedAxis = axis
                        } label: {
                            Text(axis.title + (axis == activeAxis ? " 측정" : " 완료"))
                                .font(Theme.font(12, weight: .bold))
                                .frame(maxWidth: .infinity, minHeight: 32)
                                .foregroundStyle(axis == activeAxis ? Theme.ink : Theme.sage)
                                .background(axis == activeAxis ? Theme.butter : Theme.sageSoft, in: Capsule())
                        }.buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24).padding(.top, 12).padding(.bottom, 17)

                VesselPhotoView(mode: .dimensions, vessel: draft.vessel ?? .example)
                    .aspectRatio(402 / 365, contentMode: .fit)
                    .overlay(alignment: .bottomTrailing) {
                        Button { showCamera = true } label: {
                            Label("카메라로 재기", systemImage: "camera")
                                .font(Theme.font(11, weight: .medium)).padding(10)
                                .background(Theme.cream, in: Capsule())
                        }
                        .padding(14).buttonStyle(.plain)
                    }

                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top) {
                        Text("손잡이를 제외한 내부 치수를 맞춰주세요")
                            .font(Theme.font(12)).foregroundStyle(Theme.muted)
                        Spacer(minLength: 0)
                        Menu {
                            Picker("용기 모양", selection: $draft.shape) {
                                ForEach(VesselShape.allCases) { Text($0.title).tag($0) }
                            }
                        } label: { Image(systemName: "slider.horizontal.3") }
                        .accessibilityLabel("용기 모양 선택")
                    }
                    HStack(spacing: 12) {
                        dimensionField(.width, text: $draft.width)
                        dimensionField(.depth, text: $draft.depth)
                        dimensionField(.height, text: $draft.height)
                    }
                    HStack {
                        Text("예상 용량").font(Theme.font(15, weight: .bold))
                        Spacer()
                        Text(draft.vessel.map { "\($0.capacity.mlText) ml" } ?? "— ml")
                            .font(Theme.font(28, weight: .bold)).contentTransition(.numericText())
                    }
                    .foregroundStyle(Theme.sage).padding(18).frame(minHeight: 68)
                    .background(Theme.sageSoft, in: RoundedRectangle(cornerRadius: 20))
                    Text(draft.vessel == nil ? "각 치수를 0보다 크고 100 cm 이하로 입력해주세요." :
                         (draft.isExample ? "예시 치수예요. 실제 용기의 내부 치수로 바꿔주세요." :
                            "\(draft.shape.title) · 단면이 일정한 용기를 기준으로 계산해요."))
                        .font(Theme.font(11)).foregroundStyle(Theme.muted)
                }
                .padding(24)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            Button("이 용기로 계량하기") {
                focusedAxis = nil
                if let vessel = draft.vessel { onUse(vessel) }
            }
            .buttonStyle(PrimaryButtonStyle()).disabled(draft.vessel == nil)
            .accessibilityIdentifier("useVessel")
            .padding(.horizontal, 24).padding(.top, 10).padding(.bottom, 6)
            .background(Theme.cream)
        }
        .measurementPage(title: "직접 치수 측정")
        .onChange(of: [draft.width, draft.depth, draft.height, draft.shape.rawValue]) {
            draft.isExample = false
        }
        .sheet(isPresented: $showCamera) {
            ARMeasurementSheet { dimensions in
                draft.width = dimensions[0].cmText
                draft.depth = dimensions[1].cmText
                draft.height = dimensions[2].cmText
                draft.isExample = false
            }
        }
    }

    private func dimensionField(_ axis: DimensionAxis, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(axis.title).font(Theme.font(12)).foregroundStyle(Theme.muted)
            HStack(spacing: 2) {
                TextField(axis.title, text: text)
                    .keyboardType(.decimalPad).focused($focusedAxis, equals: axis)
                    .accessibilityIdentifier("dimension-\(axis.rawValue)")
                Text("cm").font(Theme.font(14, weight: .bold))
            }.font(Theme.font(19, weight: .bold))
        }
        .padding(12).frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
        .background(Theme.paper, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.line))
    }
}
