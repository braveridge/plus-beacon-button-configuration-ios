import Foundation
import CoreBluetooth

enum CharacteristicUUID: String, CaseIterable {
    case beacon0uuid = "0101"
    case beacon0major = "0102"
    case beacon0minor = "0103"
    case beacon1uuid = "0104"
    case beacon1major = "0105"
    case beacon1minor = "0106"
    case beacon2uuid = "0107"
    case beacon2major = "0108"
    case beacon2minor = "0109"
    case adInterval = "010A"
    case bleMode = "010B"
    case adSendTime = "010C"
    case txPower = "010D"
    case measuredPower = "010E"
    case batteryThreshold = "010F"
    case register = "0110"
    
    case fwVersion = "0201"
    case bvDeviceId = "0202"

    case pincodeInput = "0301"
    case pincodeSetting = "0302"

    private static let basePrefix = "f302"
    private static let baseSuffix = "-f805-4464-ac1f-d2fa7baf94ed"

    var uuidString: String {
        Self.basePrefix + rawValue + Self.baseSuffix
    }

    var uuid: CBUUID {
        CBUUID(string: uuidString)
    }
}
