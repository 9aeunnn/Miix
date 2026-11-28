import Foundation

enum DimensionAxis: Int, CaseIterable, Identifiable {
    case width, depth, height
    var id: Self { self }
    var title: String { ["가로", "세로", "높이"][rawValue] }
}

struct VesselDraft {
    var id: UUID
    var name: String
    var width: String
    var depth: String
    var height: String
    var shape: VesselShape
    var isExample: Bool

    init(_ vessel: Vessel = .example) {
        id = vessel.id
        name = vessel.name
        width = vessel.width.cmText
        depth = vessel.depth.cmText
        height = vessel.height.cmText
        shape = vessel.shape
        isExample = vessel.isExample
    }
    var vessel: Vessel? {
        guard let w = Self.number(width), let d = Self.number(depth), let h = Self.number(height) else { return nil }
        let vessel = Vessel(id: id, name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            width: w, depth: d, height: h, shape: shape, isExample: isExample)
        return vessel.isValid ? vessel : nil
    }
    static func number(_ text: String) -> Double? {
        Double(text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "."))
    }
}
