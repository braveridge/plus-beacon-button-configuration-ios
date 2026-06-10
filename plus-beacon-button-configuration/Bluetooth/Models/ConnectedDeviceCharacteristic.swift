import Foundation
import CoreBluetooth

enum ConnectedDeviceCharacteristic: String, CaseIterable, Identifiable {
    case fwVersion
    case deviceId
    case beacon0UUID
    case beacon0Major
    case beacon0Minor
    case beacon1UUID
    case beacon1Major
    case beacon1Minor
    case beacon2UUID
    case beacon2Major
    case beacon2Minor
    case advertisingInterval
    case bleMode
    case advertisingTime
    case txPower
    case pincode

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fwVersion: return "FW Version"
        case .deviceId: return "Device ID"
        case .beacon0UUID: return "Beacon0 UUID"
        case .beacon0Major: return "Beacon0 Major"
        case .beacon0Minor: return "Beacon0 Minor"
        case .beacon1UUID: return "Beacon1 UUID"
        case .beacon1Major: return "Beacon1 Major"
        case .beacon1Minor: return "Beacon1 Minor"
        case .beacon2UUID: return "Beacon2 UUID"
        case .beacon2Major: return "Beacon2 Major"
        case .beacon2Minor: return "Beacon2 Minor"
        case .advertisingInterval: return "Advertising Interval"
        case .bleMode: return "BLE Mode"
        case .advertisingTime: return "Advertising Time"
        case .txPower: return "Tx Power"
        case .pincode: return "Pincode"
        }
    }

    var characteristicUUID: CBUUID {
        switch self {
        case .fwVersion: return CharacteristicUUID.fwVersion.uuid
        case .deviceId: return CharacteristicUUID.bvDeviceId.uuid
        case .beacon0UUID: return CharacteristicUUID.beacon0uuid.uuid
        case .beacon0Major: return CharacteristicUUID.beacon0major.uuid
        case .beacon0Minor: return CharacteristicUUID.beacon0minor.uuid
        case .beacon1UUID: return CharacteristicUUID.beacon1uuid.uuid
        case .beacon1Major: return CharacteristicUUID.beacon1major.uuid
        case .beacon1Minor: return CharacteristicUUID.beacon1minor.uuid
        case .beacon2UUID: return CharacteristicUUID.beacon2uuid.uuid
        case .beacon2Major: return CharacteristicUUID.beacon2major.uuid
        case .beacon2Minor: return CharacteristicUUID.beacon2minor.uuid
        case .advertisingInterval: return CharacteristicUUID.adInterval.uuid
        case .bleMode: return CharacteristicUUID.bleMode.uuid
        case .advertisingTime: return CharacteristicUUID.adSendTime.uuid
        case .txPower: return CharacteristicUUID.txPower.uuid
        case .pincode: return CharacteristicUUID.pincodeSetting.uuid
        }
    }

    var isReadOnly: Bool {
        switch self {
        case .fwVersion, .deviceId:
            return true
        default:
            return false
        }
    }
}
