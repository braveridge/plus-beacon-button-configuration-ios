import Foundation
import CoreBluetooth

@MainActor
final class BluetoothPlatformAdapter {
    private let bluetoothManager = BluetoothCentralManager.shared
    private let eventBridge = ConnectedPeripheralEventBridge.shared
    private let connectedDevice = ConnectedPeripheralStore.shared

    var scanCandidates: [FoundBLEIBeaconCandidate] {
        bluetoothManager.bleIBeaconCandidates.sorted {
            if $0.rssi != $1.rssi { return $0.rssi > $1.rssi }
            return $0.lastSeen > $1.lastSeen
        }
    }

    var connectionState: BluetoothState { eventBridge.cbState }
    var connectedSnapshot: ConnectedBeaconDeviceSnapshot { ConnectedBeaconDeviceSnapshot(connected: connectedDevice.config) }
    var connectedRawBLEMode: String {
        connectedDevice.config.beaconServicece.bleMode == "LongRange(iOS検出不可)" ? "0" :
        connectedDevice.config.beaconServicece.bleMode == "ボタン検知モード" ? "1" :
        connectedDevice.config.beaconServicece.bleMode
    }
    var connectedRawAdvertisingTime: String { connectedDevice.config.beaconServicece.adSendTime }
    var connectedRawTxPower: String {
        switch connectedDevice.config.beaconServicece.txPower {
        case "+8dBm": return "0"
        case "+4dBm": return "1"
        case "0dBm": return "2"
        case "-4dBm": return "3"
        case "-8dBm": return "4"
        case "-20dBm": return "5"
        case "-30dBm": return "6"
        default: return ""
        }
    }

    func startScan() {
        bluetoothManager.startScan()
    }

    func stopScan() {
        bluetoothManager.stopScan()
    }

    func connect(candidate: FoundBLEIBeaconCandidate, pincode: String) {
        bluetoothManager.connect(to: candidate.peripheralID, pincode: pincode)
    }

    func disconnect() {
        eventBridge.disconnect()
    }

    func refreshConnectedDevice() {
        eventBridge.readAllCconfig()
    }

    func readCharacteristic(_ field: ConnectedDeviceCharacteristic) {
        bluetoothManager.readValue(uuid: field.characteristicUUID)
    }

    func writeCharacteristic(data: Data, field: ConnectedDeviceCharacteristic) {
        bluetoothManager.writeValue(data: data, uuid: field.characteristicUUID)
    }

    func writeConnectedPincode(_ newPincode: String) {
        bluetoothManager.setPincode(newPincode: newPincode)
    }

    func registerConnectedConfiguration() {
        bluetoothManager.register()
    }
}
