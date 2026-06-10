import Foundation
import CoreLocation

@MainActor
final class BeaconPlatformAdapter {
    private let rangingManager = CoreLocationBeaconRanger.shared

    var authorizationStatus: CLAuthorizationStatus { rangingManager.authorization }
    var isScanning: Bool { rangingManager.isRanning }
    var detectedBeacons: [DiscoveredIBeacon] { rangingManager.beacons }

    func startRegisteredScan(registrations: [RegisteredBeacon]) {
        let uuids = Array(Set(registrations.compactMap { UUID(uuidString: $0.identity.uuid.hyphenated) }))
        rangingManager.refresh(uuids: uuids)
    }

    func stop() {
        rangingManager.stop()
    }
}
