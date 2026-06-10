import Foundation

struct BeaconSlotConfiguration: Equatable, Codable, Identifiable {
    let slotIndex: Int
    var identity: BeaconIdentity

    var id: Int { slotIndex }
    var slotTitle: String { "Beacon\(slotIndex)" }
}
