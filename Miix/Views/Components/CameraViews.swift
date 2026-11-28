import SwiftUI
import AVFoundation
import ARKit
import SceneKit

struct ARMeasurementSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onComplete: ([Double]) -> Void
    @State private var authorized: Bool?
    @State private var dimensions: [Double] = []
    @State private var message = "용기의 내부 가로 양 끝을 차례로 터치해주세요."
    @State private var resetID = UUID()

    var body: some View {
        NavigationStack {
            Group {
                if !ARWorldTrackingConfiguration.isSupported {
                    ContentUnavailableView("AR 측정을 사용할 수 없어요", systemImage: "ruler",
                                           description: Text("실제 iPhone에서 이용하거나, 자로 잰 내부 치수를 직접 입력해주세요."))
                } else if authorized == true {
                    VStack(spacing: 16) {
                        Text("\(min(dimensions.count + 1, 3))/3 · \(DimensionAxis.allCases[min(dimensions.count, 2)].title)")
                            .font(Theme.font(20, weight: .bold)).padding(.top)
                        ARDistanceSurface(message: $message) { distance in
                            guard dimensions.count < 3 else { return }
                            dimensions.append(distance)
                            if dimensions.count == 3 {
                                onComplete(dimensions)
                                dismiss()
                            } else {
                                message = "\(DimensionAxis.allCases[dimensions.count].title)의 내부 양 끝을 터치해주세요."
                            }
                        }
                        .id(resetID).clipShape(RoundedRectangle(cornerRadius: 20))
                        Text(message).font(Theme.font(15, weight: .medium))
                            .multilineTextAlignment(.center)
                        Text("주변을 천천히 비춰 표면을 인식해주세요. 투명하거나 반사되는 용기는 오차가 커요. 측정 후 내부 치수를 보정해주세요.")
                            .font(Theme.font(12)).foregroundStyle(Theme.muted)
                        Button("처음부터 다시 측정") {
                            dimensions = []; resetID = UUID()
                            message = "용기의 내부 가로 양 끝을 차례로 터치해주세요."
                        }.padding(.bottom)
                    }.padding(.horizontal, 20)
                } else if authorized == false {
                    CameraPermissionView()
                } else {
                    ProgressView("카메라 권한 확인 중")
                }
            }
            .background(Theme.cream).navigationTitle("카메라로 치수 재기")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly)
                }
            }
            .tint(Theme.sage)
        }
        .task {
            guard ARWorldTrackingConfiguration.isSupported else { return }
            authorized = await AVCaptureDevice.requestAccess(for: .video)
        }
    }
}

private struct ARDistanceSurface: UIViewRepresentable {
    @Binding var message: String
    let onDistance: (Double) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    func makeUIView(context: Context) -> ARSCNView {
        let view = ARSCNView(frame: .zero)
        view.scene = SCNScene()
        view.debugOptions = [.showFeaturePoints]
        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = [.horizontal, .vertical]
        view.session.run(configuration)
        context.coordinator.view = view
        view.addGestureRecognizer(UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tap(_:))))
        return view
    }

    func updateUIView(_ view: ARSCNView, context: Context) { context.coordinator.parent = self }

    static func dismantleUIView(_ view: ARSCNView, coordinator: Coordinator) {
        view.session.pause()
    }

    final class Coordinator: NSObject {
        var parent: ARDistanceSurface
        weak var view: ARSCNView?
        private var firstPoint: SIMD3<Float>?
        private var marker: SCNNode?

        init(parent: ARDistanceSurface) { self.parent = parent }

        @objc func tap(_ gesture: UITapGestureRecognizer) {
            guard let view, let query = view.raycastQuery(from: gesture.location(in: view),
                                                         allowing: .estimatedPlane, alignment: .any),
                  let result = view.session.raycast(query).first else {
                parent.message = "표면을 찾지 못했어요. 주변을 천천히 비춘 뒤 다시 터치해주세요."
                return
            }
            let column = result.worldTransform.columns.3
            let point = SIMD3<Float>(column.x, column.y, column.z)
            if let firstPoint {
                let centimetres = Double(simd_distance(firstPoint, point)) * 100
                guard centimetres > 0.1, centimetres <= 100 else {
                    parent.message = "두 점 사이를 0.1 ~ 100 cm 범위로 다시 선택해주세요."
                    return
                }
                self.firstPoint = nil
                marker?.removeFromParentNode()
                parent.onDistance(centimetres)
            } else {
                firstPoint = point
                let sphere = SCNSphere(radius: 0.003)
                sphere.firstMaterial?.diffuse.contents = UIColor(Theme.sage)
                let node = SCNNode(geometry: sphere)
                node.simdPosition = point
                view.scene.rootNode.addChildNode(node)
                marker = node
                parent.message = "첫 점을 선택했어요. 반대쪽 내부 끝을 터치해주세요."
            }
        }
    }
}

struct CameraCaptureSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onCapture: (UIImage) -> Void
    @State private var authorized: Bool?

    var body: some View {
        NavigationStack {
            Group {
                if !UIImagePickerController.isSourceTypeAvailable(.camera) {
                    ContentUnavailableView("카메라가 없는 환경이에요", systemImage: "camera",
                                           description: Text("실제 iPhone에서 촬영해주세요. 시뮬레이터에서는 예시 용기로 화면을 확인할 수 있어요."))
                } else if authorized == true {
                    NativeCamera(onCapture: onCapture, onCancel: { dismiss() })
                        .ignoresSafeArea()
                } else if authorized == false {
                    CameraPermissionView()
                } else { ProgressView("카메라 권한 확인 중") }
            }
            .background(Theme.cream).navigationTitle("용기 촬영")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly)
                }
            }
        }
        .task {
            guard UIImagePickerController.isSourceTypeAvailable(.camera) else { return }
            authorized = await AVCaptureDevice.requestAccess(for: .video)
        }
    }
}

private struct CameraPermissionView: View {
    var body: some View {
        ContentUnavailableView {
            Label("카메라 접근을 허용해주세요", systemImage: "camera")
        } description: {
            Text("설정에서 카메라 접근을 허용하면 용기 촬영과 AR 치수 측정을 사용할 수 있어요.")
        } actions: {
            if let url = URL(string: UIApplication.openSettingsURLString) {
                Link("설정 열기", destination: url).buttonStyle(.borderedProminent)
            }
        }
    }
}

private struct NativeCamera: UIViewControllerRepresentable {
    let onCapture: (UIImage) -> Void
    let onCancel: () -> Void
    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }
    func updateUIViewController(_ picker: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: NativeCamera
        init(parent: NativeCamera) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { parent.onCapture(image) }
            else { parent.onCancel() }
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.onCancel() }
    }
}
