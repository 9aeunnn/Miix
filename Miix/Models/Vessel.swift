import Foundation

enum VesselShape: String, Codable, CaseIterable, Identifiable {
    case ellipticalCylinder, rectangular
    var id: Self { self }
    var title: String { self == .ellipticalCylinder ? "둥근 용기" : "사각 용기" }
}

/// Internal dimensions in centimetres. One cubic centimetre equals one millilitre.
struct Vessel: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var width: Double
    var depth: Double
    var height: Double
    var shape: VesselShape = .ellipticalCylinder
    var isExample = false

    static var example: Vessel {
        Vessel(name: "유리 머그컵", width: 8, depth: 8, height: 10, isExample: true)
    }
    var isValid: Bool {
        [width, depth, height].allSatisfy { $0.isFinite && $0 > 0 && $0 <= 100 }
    }
    var baseArea: Double {
        guard isValid else { return 0 }
        switch shape {
        case .ellipticalCylinder: return .pi * width * depth / 4
        case .rectangular: return width * depth
        }
    }
    var capacity: Double { baseArea * height }
    func fillHeight(for millilitres: Double) -> Double {
        guard baseArea > 0, millilitres.isFinite else { return 0 }
        return min(max(millilitres, 0), capacity) / baseArea
    }
    func clampedVolume(_ value: Double) -> Double {
        value.isFinite ? min(max(value, 0), capacity) : 0
    }
}

struct MeasurementRecord: Identifiable, Codable {
    var id = UUID()
    var date = Date()
    let vessel: Vessel
    let millilitres: Double
    var fillHeight: Double { vessel.fillHeight(for: millilitres) }
}

extension Double {
    var mlText: String { formatted(.number.precision(.fractionLength(0))) }
    var cmText: String { formatted(.number.precision(.fractionLength(1))) }
}
