import Foundation
import Observation

/// MV: the observable domain model owns vessels, records, and persistence.
/// Navigation and editing state belong to the SwiftUI views.
@Observable
final class BakingModel {
    private(set) var vessels: [Vessel] = []
    private(set) var records: [MeasurementRecord] = []
    private(set) var storageError: String?
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let storageKey = "miix.baking-library.v1"

    private struct Library: Codable {
        var vessels: [Vessel]
        var records: [MeasurementRecord]
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        guard let data = defaults.data(forKey: storageKey) else { return }
        do {
            let library = try JSONDecoder().decode(Library.self, from: data)
            vessels = library.vessels.filter(\.isValid)
            records = library.records.filter {
                $0.vessel.isValid && $0.millilitres.isFinite && $0.millilitres >= 0
                    && $0.millilitres <= $0.vessel.capacity
            }
        } catch {
            storageError = "저장된 데이터를 읽지 못했어요."
        }
    }
    func save(_ vessel: Vessel) {
        guard vessel.isValid else { return }
        if let index = vessels.firstIndex(where: { $0.id == vessel.id }) {
            vessels[index] = vessel
        } else { vessels.append(vessel) }
        persist()
    }
    func record(_ volume: Double, in vessel: Vessel) {
        guard vessel.isValid, volume.isFinite, volume > 0, volume <= vessel.capacity else { return }
        records.insert(MeasurementRecord(vessel: vessel, millilitres: volume), at: 0)
        persist()
    }
    func deleteVessels(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) { vessels.remove(at: index) }
        persist()
    }
    func deleteRecords(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) { records.remove(at: index) }
        persist()
    }
    private func persist() {
        do {
            let data = try JSONEncoder().encode(Library(vessels: vessels, records: records))
            defaults.set(data, forKey: storageKey)
            storageError = nil
        } catch { storageError = "변경 사항을 저장하지 못했어요." }
    }
}
