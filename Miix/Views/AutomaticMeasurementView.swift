import SwiftUI

/// The automatic-recognition design is a clearly labelled demonstration.
/// Capturing a photo never manufactures physical dimensions from a 2D image.
struct AutomaticMeasurementView: View {
    var onUse: (Vessel) -> Void
    @State private var vessel = Vessel.example
    @State private var showCorrection = false
    @State private var showCapture = false
    @State private var capturedImage: UIImage?

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text("용기 전체가 화면 안에 들어오게 해주세요")
                    .font(Theme.font(12)).foregroundStyle(Theme.muted)
                    .padding(.top, 14).padding(.bottom, 24)
                VesselPhotoView(mode: .recognition, vessel: vessel, capturedImage: capturedImage)
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(alignment: .bottomTrailing) {
                        Button { showCapture = true } label: {
                            Label("용기 촬영", systemImage: "camera")
                                .font(Theme.font(11, weight: .medium)).padding(10)
                                .background(Theme.cream, in: Capsule())
                        }.padding(14).buttonStyle(.plain)
                    }
                VStack(alignment: .leading, spacing: 10) {
                    Text(vessel.name).font(Theme.font(19, weight: .bold))
                    HStack(spacing: 12) {
                        Text("예상 용량").font(Theme.font(14)).foregroundStyle(Theme.muted)
                        Text("\(vessel.capacity.mlText) ml").font(Theme.font(28, weight: .bold))
                            .foregroundStyle(Theme.sage)
                    }
                    Text("촬영 환경에 따라 오차가 있을 수 있어요")
                        .font(Theme.font(11)).foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(18).miixCard()
                .padding(.horizontal, 24).padding(.top, 24)
                Text(capturedImage != nil ? "사진 촬영 완료 · 실제 내부 치수를 입력해주세요." :
                     "자동 인식은 예시 화면이에요. 실제 계량은 치수를 입력해주세요.")
                    .font(Theme.font(11)).foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center).padding(.horizontal, 24).padding(.top, 14)
                Button("치수 보정") { showCorrection = true }
                    .font(Theme.font(14, weight: .medium)).foregroundStyle(Theme.muted)
                    .padding(.vertical, 18).accessibilityIdentifier("correctDimensions")
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button("목표 용량 설정") { onUse(vessel) }
                .buttonStyle(PrimaryButtonStyle()).padding(.horizontal, 24)
                .padding(.top, 10).padding(.bottom, 6).background(Theme.cream)
        }
        .measurementPage(title: "카메라 자동 측정")
        .sheet(isPresented: $showCorrection) {
            VesselEditorSheet(vessel: vessel, title: "치수 보정") { vessel = $0 }
        }
        .sheet(isPresented: $showCapture) {
            CameraCaptureSheet { image in
                capturedImage = image
                showCapture = false
                // A photo contains no reliable absolute scale; request dimensions.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { showCorrection = true }
            }
        }
    }
}
