import Foundation
import CoreLocation

@MainActor
final class BeaconRepository {
    private let gateway: BeaconPlatformAdapter

    init(gateway: BeaconPlatformAdapter) {
        self.gateway = gateway
    }

    var authorizationStatus: CLAuthorizationStatus { gateway.authorizationStatus }
    var isScanning: Bool { gateway.isScanning }
    var detectedBeacons: [DiscoveredIBeacon] { gateway.detectedBeacons }

    func startRegisteredScan(registrations: [RegisteredBeacon]) {
        gateway.startRegisteredScan(registrations: registrations)
    }

    func stop() {
        gateway.stop()
    }
}
