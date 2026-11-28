import SwiftUI

enum VesselPhotoMode { case dimensions, recognition, pouring }

struct VesselPhotoView: View {
    let mode: VesselPhotoMode
    let vessel: Vessel
    var target: Double = 200
    var current: Double = 150
    var capturedImage: UIImage?

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            ZStack {
                if let capturedImage {
                    Image(uiImage: capturedImage).resizable().scaledToFill()
                        .frame(width: size.width, height: size.height).clipped()
                } else {
                    Image("GlassMug").resizable().scaledToFill()
                        .frame(width: size.width, height: size.height).clipped()
                }
                if capturedImage == nil {
                    Canvas { context, canvasSize in
                        drawOverlays(context: &context, size: canvasSize)
                    }
                    .accessibilityHidden(true)
                }
                if mode == .dimensions {
                    badge("가로 \(vessel.width.cmText) cm", dark: false)
                        .position(x: size.width * 0.475, y: size.height * 0.12)
                    badge("높이 \(vessel.height.cmText) cm", dark: false)
                        .position(x: size.width * 0.475, y: size.height * 0.54)
                } else if mode == .recognition {
                    badge(capturedImage != nil ? "치수 입력 필요" :
                          (vessel.isExample ? "예시 · 용기 인식 완료" : "입력한 치수 적용"), dark: true)
                        .position(x: size.width / 2, y: 40)
                } else {
                    let ratio = vessel.capacity > 0 ? target / vessel.capacity : 0
                    let y = size.height * (0.85 - 0.65 * ratio)
                    badge("여기까지 · \(target.mlText) ml", dark: true)
                        .position(x: size.width * 0.72, y: max(20, y - 24))
                    badge("\(vessel.fillHeight(for: target).cmText) cm", dark: false)
                        .position(x: size.width * 0.16, y: (y + size.height * 0.85) / 2)
                }
            }
            .clipped()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(mode == .pouring ?
                            "목표 \(target.mlText) ml, 바닥에서 \(vessel.fillHeight(for: target).cmText) cm" :
                            "계량 안내 예시 이미지. 내부 가로 \(vessel.width.cmText), 세로 \(vessel.depth.cmText), 높이 \(vessel.height.cmText) 센티미터")
    }

    private func badge(_ text: String, dark: Bool) -> some View {
        Text(text).font(Theme.font(12, weight: .bold))
            .foregroundStyle(dark ? Theme.paper : Theme.sage)
            .padding(.horizontal, 14).padding(.vertical, 7)
            .background(dark ? Theme.sage : Theme.sageSoft, in: Capsule())
            .fixedSize()
    }

    private func drawOverlays(context: inout GraphicsContext, size: CGSize) {
        let w = size.width, h = size.height
        let left = w * 0.255, right = w * 0.695
        let top = h * 0.20, bottom = h * 0.85
        let green = GraphicsContext.Shading.color(Theme.sage)
        switch mode {
        case .dimensions:
            var outline = Path()
            outline.move(to: CGPoint(x: left, y: top + 8))
            outline.addLine(to: CGPoint(x: right, y: top + 8))
            outline.move(to: CGPoint(x: left - 7, y: top + 8))
            outline.addLine(to: CGPoint(x: left - 7, y: bottom))
            context.stroke(outline, with: green, lineWidth: 1.5)
        case .recognition:
            let body = CGRect(x: left, y: top + 12, width: right - left, height: bottom - top - 12)
            context.stroke(Path(roundedRect: body, cornerRadius: 12), with: green, lineWidth: 2)
            context.stroke(Path(ellipseIn: CGRect(x: left, y: top, width: right - left, height: 24)), with: green, lineWidth: 2)
            for x in [left, right] {
                for y in [top + 12, bottom - 10] {
                    let dot = Path(ellipseIn: CGRect(x: x - 4, y: y - 4, width: 8, height: 8))
                    context.fill(dot, with: .color(Theme.paper))
                    context.stroke(dot, with: green, lineWidth: 1.5)
                }
            }
        case .pouring:
            guard vessel.capacity > 0 else { return }
            let fillY = bottom - (bottom - top) * vessel.clampedVolume(current) / vessel.capacity
            let targetY = bottom - (bottom - top) * vessel.clampedVolume(target) / vessel.capacity
            let liquid = CGRect(x: left + 2, y: fillY, width: right - left - 4, height: max(0, bottom - fillY))
            if liquid.height > 0 {
                context.fill(Path(roundedRect: liquid, cornerRadius: 8), with: .color(Theme.cream.opacity(0.92)))
                context.fill(Path(ellipseIn: CGRect(x: liquid.minX, y: fillY - 9, width: liquid.width, height: 18)), with: .color(Theme.paper.opacity(0.75)))
            }
            var targetLine = Path()
            targetLine.move(to: CGPoint(x: left - 12, y: targetY))
            targetLine.addLine(to: CGPoint(x: right + 8, y: targetY))
            context.stroke(targetLine, with: green, style: StrokeStyle(lineWidth: 2, dash: [7, 5]))
            var heightLine = Path()
            heightLine.move(to: CGPoint(x: left - 23, y: targetY))
            heightLine.addLine(to: CGPoint(x: left - 23, y: bottom))
            for (y, sign) in [(targetY, 1.0), (bottom, -1.0)] {
                heightLine.move(to: CGPoint(x: left - 29, y: y + 6 * sign))
                heightLine.addLine(to: CGPoint(x: left - 23, y: y))
                heightLine.addLine(to: CGPoint(x: left - 17, y: y + 6 * sign))
            }
            context.stroke(heightLine, with: green, lineWidth: 1.5)
        }
    }
}
