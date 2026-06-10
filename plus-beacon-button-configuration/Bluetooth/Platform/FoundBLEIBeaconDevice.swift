import Foundation
import CoreBluetooth
import SwiftUI

struct FoundBLEIBeaconCandidate: Identifiable, Equatable {
    let peripheralID: UUID

    var id: UUID { peripheralID }
    var localName: String?
    var name: String
    var rssi: Int
    var lastSeen: Date
    var isConnectable: Bool?
    var beaconUUID: String?
    var beaconMajorHex: String?
    var beaconMinorHex: String?

    var displayName: String {
        let candidate = (localName?.isEmpty == false ? localName : name)
        guard let candidate, !candidate.isEmpty else { return "Unknown" }
        return candidate
    }

    var beaconIdentityDisplayText: String? {
        guard let beaconUUID, let beaconMajorHex, let beaconMinorHex else { return nil }
        return "\(beaconUUID) / \(beaconMajorHex) / \(beaconMinorHex)"
    }
}
