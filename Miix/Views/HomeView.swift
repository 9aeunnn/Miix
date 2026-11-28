import SwiftUI

private enum MeasurementRoute: Hashable {
    case manual, automatic, pour(Vessel)
}

struct HomeNavigationView: View {
    @State private var path: [MeasurementRoute] = []
    var body: some View {
        NavigationStack(path: $path) {
            HomeView { path.append(.manual) } automatic: { path.append(.automatic) }
                .navigationDestination(for: MeasurementRoute.self) { route in
                    switch route {
                    case .manual: ManualMeasurementView { path.append(.pour($0)) }
                    case .automatic: AutomaticMeasurementView { path.append(.pour($0)) }
                    case .pour(let vessel): PourGuidanceView(vessel: vessel)
                    }
                }
        }
    }
}

struct HomeView: View {
    var manual: () -> Void
    var automatic: () -> Void
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("우리 집 컵이\n계량컵으로")
                        .font(Theme.font(32, weight: .bold, relativeTo: .largeTitle))
                        .lineSpacing(6)
                        .accessibilityAddTraits(.isHeader)
                    Text("병이나 머그컵으로 필요한 만큼 정확하게")
                        .font(Theme.font(13)).foregroundStyle(Theme.muted)
                        .padding(.top, 16)
                    Text("내 용기로 간편하게")
                        .font(Theme.font(12, weight: .bold))
                        .padding(.leading, 24).padding(.top, 48).padding(.bottom, 30)
                    VStack(spacing: 12) {
                        MethodCard(title: "직접 치수 측정", subtitle: "가로 · 세로 · 높이를 차례로 측정해요",
                                   image: "MeasureRuler", action: manual)
                        MethodCard(title: "카메라 자동 측정", subtitle: "용기를 촬영하면 부피를 추정해요",
                                   image: "MeasureCamera", action: automatic)
                    }
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 24).padding(.top, 22)
                .frame(minHeight: geometry.size.height, alignment: .topLeading)
            }
            .scrollIndicators(.hidden)
        }
        .background(Theme.cream.ignoresSafeArea()).foregroundStyle(Theme.ink)
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct MethodCard: View {
    let title: String
    let subtitle: String
    let image: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(image).frame(width: 48, height: 48)
                    .background(Theme.sageSoft, in: RoundedRectangle(cornerRadius: 14))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 5) {
                    Text(title).font(Theme.font(18, weight: .bold))
                    Text(subtitle).font(Theme.font(11)).foregroundStyle(Theme.muted)
                }
                Spacer(minLength: 0)
            }
            .padding(16).frame(maxWidth: .infinity, minHeight: 94, alignment: .leading)
            .miixCard(fill: Theme.cream).contentShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(image == "MeasureRuler" ? "manualMeasurement" : "automaticMeasurement")
    }
}
