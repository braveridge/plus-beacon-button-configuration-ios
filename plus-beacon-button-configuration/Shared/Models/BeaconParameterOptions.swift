import Foundation

protocol BeaconButtonOption: CaseIterable, Identifiable, Hashable {
    var id: String { get }
    var title: String { get }
}

enum AdvertisingIntervalOption: Int, CaseIterable, Codable, BeaconButtonOption {
    case milliseconds10 = 10
    case milliseconds100 = 100
    case milliseconds1000 = 1000

    var id: String { String(rawValue) }

    var milliseconds: Int { rawValue }

    var title: String {
        switch self {
        case .milliseconds10:
            return "0.01秒 (10ms)"
        case .milliseconds100:
            return "0.1秒 (100ms)"
        case .milliseconds1000:
            return "1秒 (1000ms)"
        }
    }

    init(milliseconds: Int) {
        self = Self(rawValue: milliseconds) ?? .milliseconds1000
    }
}

enum BeaconButtonBLEMode: String, CaseIterable, Codable, BeaconButtonOption {
    case longRange = "0"
    case buttonMode = "1"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .longRange:
            return "不明"
        case .buttonMode:
            return "ボタン検知モード"
        }
    }

    var bleHexValue: String {
        switch self {
        case .longRange:
            return "00"
        case .buttonMode:
            return "01"
        }
    }

    init(nfcRawValue: String) {
        self = Self(rawValue: nfcRawValue.trimmingCharacters(in: .whitespacesAndNewlines)) ?? .longRange
    }

    init(bleHexValue: String) {
        switch bleHexValue.lowercased() {
        case "01":
            self = .buttonMode
        default:
            self = .longRange
        }
    }
}

enum AdvertisingTimeOption: String, CaseIterable, Codable, BeaconButtonOption {
    case continuous = "0"
    case seconds10 = "10"
    case seconds20 = "20"
    case seconds30 = "30"
    case seconds60 = "60"
    case seconds3600 = "3600"
    case seconds86400 = "86400"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .continuous: return "連続発信"
        case .seconds10: return "10秒"
        case .seconds20: return "20秒"
        case .seconds30: return "30秒"
        case .seconds60: return "60秒"
        case .seconds3600: return "3600秒"
        case .seconds86400: return "86400秒"
        }
    }

    var bleLittleEndianHex: String {
        rawValue.decimalToLittleEndianHexString(byteCount: 4) ?? "00000000"
    }

    init(nfcRawValue: String) {
        self = Self(rawValue: nfcRawValue.trimmingCharacters(in: .whitespacesAndNewlines)) ?? .continuous
    }

    init(bleHexValue: String) {
        let normalized = HexCodec.normalize(bleHexValue, length: 8)
        let pairs = stride(from: 0, to: normalized.count, by: 2).map {
            String(normalized.dropFirst($0).prefix(2))
        }
        let littleEndianHex = pairs.reversed().joined()
        let decimalString = String(Int(littleEndianHex, radix: 16) ?? 0)
        self = Self(rawValue: decimalString) ?? .continuous
    }
}

enum TxPowerOption: String, CaseIterable, Codable, BeaconButtonOption {
    case plus8 = "0"
    case plus4 = "1"
    case zero = "2"
    case minus4 = "3"
    case minus8 = "4"
    case minus20 = "5"
    case minus30 = "6"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .plus8: return "+8dBm"
        case .plus4: return "+4dBm"
        case .zero: return "0dBm"
        case .minus4: return "-4dBm"
        case .minus8: return "-8dBm"
        case .minus20: return "-20dBm"
        case .minus30: return "-30dBm"
        }
    }

    var bleHexValue: String {
        HexCodec.uppercased(value: Int(rawValue) ?? 0, length: 2)
    }

    init(nfcRawValue: String) {
        self = Self(rawValue: nfcRawValue.trimmingCharacters(in: .whitespacesAndNewlines)) ?? .zero
    }

    init(bleHexValue: String) {
        let normalized = HexCodec.normalize(bleHexValue, length: 2)
        let decimalString = String(Int(normalized, radix: 16) ?? 2)
        self = Self(rawValue: decimalString) ?? .zero
    }
}
