import Foundation
import CoreBluetooth
import CoreLocation

struct DiscoveredBluetoothPeripheral: Identifiable, Equatable{
    let id: UUID
    var cbPeripheral: CBPeripheral
    var name: String
    var rssi: Int
    var lastSeen: Date

    var localName: String?
    var isConnectable: Bool?
    var manufacturerData: Data?
    var serviceData: [CBUUID: Data]
    var serviceUUIDs: [CBUUID]
    var txPowerLevel: Int?

    var manufacturerHex: String { manufacturerData?.hexString ?? "" }
    var serviceDataHex: [String: String] {
        Dictionary(uniqueKeysWithValues: serviceData.map { ($0.key.uuidString, $0.value.hexString) })
    }
}


struct DiscoveredIBeacon: Identifiable, Equatable{
    var id: String { "\(uuid.uuidString)-\(major)-\(minor)" }

    let uuid: UUID
    let major: String
    let minor: String
    let rssi: Int
    let proximity: CLProximity
    let accuracy: Double
    let lastSeen: Date
    let lossRate: Double
    let batteryAlarm: Bool
    let longPress: Bool

    var majorHexString: String {
        guard let majorValue = UInt16(major, radix: 2) else { return major }
        return majorValue.hexString
    }

    var identityMajorHexString: String {
        guard let majorValue = UInt16(major, radix: 2) else { return major }
        return (majorValue & 0x3FFF).hexString
    }

    var minorHexString: String {
        guard let minorValue = UInt16(minor, radix: 2) else { return minor }
        return minorValue.hexString
    }

    var majorDecimalString: String {
        guard let majorValue = UInt16(major, radix: 2) else { return major }
        return String(majorValue)
    }

    var identityMajorDecimalString: String {
        guard let majorValue = UInt16(major, radix: 2) else { return major }
        return String(majorValue & 0x3FFF)
    }

    var minorDecimalString: String {
        guard let minorValue = UInt16(minor, radix: 2) else { return minor }
        return String(minorValue)
    }
}
