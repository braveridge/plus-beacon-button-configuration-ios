import Foundation

enum BeaconButtonValidationError: LocalizedError {
    case invalidUUID32
    case invalidMajorValue
    case invalidMinorValue
    case invalidAdvertisingInterval
    case invalidPincode

    var errorDescription: String? {
        switch self {
        case .invalidUUID32:
            return "UUID は16進数32桁で入力してください。"
        case .invalidMajorValue:
            return "major は 0〜16383 の10進数で入力してください。"
        case .invalidMinorValue:
            return "minor は 0〜65535 の10進数で入力してください。"
        case .invalidAdvertisingInterval:
            return "Advertising Interval は0以上の整数で入力してください。"
        case .invalidPincode:
            return "Pincode は16進数8桁で入力してください。"
        }
    }
}
