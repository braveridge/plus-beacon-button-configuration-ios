import Foundation

@MainActor
final class BluetoothRepository {
    private let gateway: BluetoothPlatformAdapter

    init(gateway: BluetoothPlatformAdapter) {
        self.gateway = gateway
    }

    var scanCandidates: [FoundBLEIBeaconCandidate] { gateway.scanCandidates }
    var connectionState: BluetoothState { gateway.connectionState }
    var connectedSnapshot: ConnectedBeaconDeviceSnapshot { gateway.connectedSnapshot }
    var connectedRawBLEMode: String { gateway.connectedRawBLEMode }
    var connectedRawAdvertisingTime: String { gateway.connectedRawAdvertisingTime }
    var connectedRawTxPower: String { gateway.connectedRawTxPower }

    func startScan() {
        gateway.startScan()
    }

    func stopScan() {
        gateway.stopScan()
    }

    func connect(candidate: FoundBLEIBeaconCandidate, pincode: String) {
        gateway.connect(candidate: candidate, pincode: pincode)
    }

    func disconnect() {
        gateway.disconnect()
    }

    func refreshConnectedDevice() {
        gateway.refreshConnectedDevice()
    }

    func readCharacteristic(_ field: ConnectedDeviceCharacteristic) {
        gateway.readCharacteristic(field)
    }

    func writeCharacteristic(data: Data, field: ConnectedDeviceCharacteristic) {
        gateway.writeCharacteristic(data: data, field: field)
    }

    func writeConnectedPincode(_ newPincode: String) {
        gateway.writeConnectedPincode(newPincode)
    }

    func registerConnectedConfiguration() {
        gateway.registerConnectedConfiguration()
    }
}
