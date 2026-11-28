import SwiftUI

struct PourGuidanceView: View {
    let vessel: Vessel
    @Environment(BakingModel.self) private var model
    @State private var target: Double
    @State private var current: Double
    @State private var editingVolume = false
    @State private var editingCurrent = false
    @State private var showSave = false
    @State private var confirmCompletion = false
    @State private var completed = false

    init(vessel: Vessel) {
        self.vessel = vessel
        _target = State(initialValue: min(200, vessel.capacity))
        _current = State(initialValue: vessel.isExample ? min(150, vessel.capacity) : 0)
    }

    private var remaining: Double { max(0, target - current) }
    private var progress: Double { target > 0 ? min(current / target, 1) : 0 }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HStack(spacing: 16) {
                    Text("목표 용량").font(Theme.font(13, weight: .medium))
                    Spacer(minLength: 0)
                    Button { adjustTarget(-10) } label: {
                        Image(systemName: "minus").frame(width: 32, height: 44)
                    }.disabled(target <= min(1, vessel.capacity)).accessibilityLabel("목표 용량 10 ml 줄이기")
                    Button { editingVolume = true } label: {
                        Text("\(target.mlText) ml").font(Theme.font(28, weight: .bold))
                            .monospacedDigit().contentTransition(.numericText())
                    }.accessibilityIdentifier("targetVolume")
                    Button { adjustTarget(10) } label: {
                        Image(systemName: "plus").frame(width: 32, height: 44)
                    }.disabled(target >= vessel.capacity).accessibilityLabel("목표 용량 10 ml 늘리기")
                }
                .buttonStyle(.plain).padding(.horizontal, 16).frame(minHeight: 68)
                .miixCard().padding(.horizontal, 24).padding(.top, 14).padding(.bottom, 18)

                if vessel.isExample {
                    VesselPhotoView(mode: .pouring, vessel: vessel, target: target, current: current)
                        .aspectRatio(402 / 365, contentMode: .fit)
                } else {
                    VesselDiagramView(vessel: vessel, target: target, current: current)
                        .frame(height: 330)
                }
                VStack(alignment: .leading, spacing: 10) {
                    Button { editingCurrent = true } label: {
                        HStack {
                            Text("현재 \(current.mlText) ml").font(Theme.font(17, weight: .bold))
                            Spacer()
                            Image(systemName: "pencil").font(.caption)
                        }
                    }.buttonStyle(.plain).accessibilityLabel("현재 용량 입력, \(current.mlText) ml")
                    Text(remaining > 0 ? "\(remaining.mlText) ml 더 따라주세요" :
                            (current > target ? "\((current - target).mlText) ml 덜어주세요" : "목표 용량에 도달했어요"))
                        .font(Theme.font(25, weight: .bold)).foregroundStyle(Theme.sage)
                        .contentTransition(.numericText())
                    ProgressView(value: progress).tint(Theme.sage)
                        .accessibilityLabel("목표 용량 대비 입력한 현재 용량")
                    Text("바닥에서 \(vessel.fillHeight(for: target).cmText) cm 높이까지 채워주세요")
                        .font(Theme.font(12)).foregroundStyle(Theme.muted)
                }
                .padding(18).miixCard().padding(.horizontal, 24).padding(.top, 20)

                Text(vessel.isExample ? "예시 용기 · 현재 용량 150 ml는 시연 값이에요." :
                     "입력한 치수로 계산한 높이예요. 현재 용량은 직접 입력해주세요.")
                    .font(Theme.font(11)).foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center).padding(.horizontal, 24).padding(.top, 12)
                Button("내 용기에 저장") { showSave = true }
                    .font(Theme.font(13, weight: .medium)).foregroundStyle(Theme.sage)
                    .padding(.vertical, 18)
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button(completed ? "기록했어요" : "계량 완료") { confirmCompletion = true }
                .buttonStyle(PrimaryButtonStyle()).disabled(completed)
                .accessibilityIdentifier("finishMeasurement")
                .padding(.horizontal, 24).padding(.top, 10).padding(.bottom, 6).background(Theme.cream)
        }
        .measurementPage(title: "원하는 만큼 따라요")
        .sheet(isPresented: $editingVolume) {
            VolumeEntrySheet(title: "목표 용량", value: target, upperLimit: vessel.capacity, allowZero: false) {
                target = $0; completed = false
            }
        }
        .sheet(isPresented: $editingCurrent) {
            VolumeEntrySheet(title: "현재 용량", value: current, upperLimit: vessel.capacity) {
                current = $0; completed = false
            }
        }
        .sheet(isPresented: $showSave) {
            VesselEditorSheet(vessel: vessel, title: "내 용기에 저장", editsDimensions: false) { model.save($0) }
        }
        .alert("\(target.mlText) ml 계량을 완료했나요?", isPresented: $confirmCompletion) {
            Button("기록하기") {
                model.record(target, in: vessel)
                current = target
                completed = true
            }
            Button("계속 계량", role: .cancel) {}
        } message: {
            Text("목표 높이까지 채운 것을 확인한 뒤 기록해주세요.\(vessel.isExample ? " 예시 용기는 기록에도 예시로 표시돼요." : "")")
        }
    }

    private func adjustTarget(_ change: Double) {
        withAnimation(.easeInOut(duration: 0.2)) {
            target = min(max(target + change, min(1, vessel.capacity)), vessel.capacity)
            completed = false
        }
    }
}

private struct VesselDiagramView: View {
    let vessel: Vessel
    let target: Double
    let current: Double

    var body: some View {
        VStack(spacing: 16) {
            Text("\(vessel.name) · 계산된 높이 안내")
                .font(Theme.font(12)).foregroundStyle(Theme.muted)
            GeometryReader { geometry in
                let width = min(geometry.size.width * 0.5, 190)
                let height = geometry.size.height - 20
                let targetHeight = height * target / max(vessel.capacity, 1)
                let currentHeight = height * current / max(vessel.capacity, 1)
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: vessel.shape == .rectangular ? 8 : 22)
                        .fill(Theme.paper)
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Theme.sageSoft).frame(height: currentHeight)
                    RoundedRectangle(cornerRadius: vessel.shape == .rectangular ? 8 : 22)
                        .stroke(Theme.line, lineWidth: 3)
                    VStack(spacing: 4) {
                        Text("\(target.mlText) ml · \(vessel.fillHeight(for: target).cmText) cm")
                            .font(Theme.font(12, weight: .bold)).fixedSize()
                            .foregroundStyle(Theme.sage)
                        Rectangle().fill(Theme.sage).frame(height: 2)
                    }
                    .offset(y: -targetHeight)
                }
                .frame(width: width, height: height)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
        }
        .padding(24).background(Theme.board)
        .accessibilityElement(children: .combine)
    }
}
