import Foundation

struct BeaconMajorValue: Equatable, Hashable, Codable {
    let decimalValue: Int
    static let zero = BeaconMajorValue(uncheckedDecimalValue: 0)

    init(decimalValue: Int) throws {
        guard (0...16383).contains(decimalValue) else {
            throw BeaconButtonValidationError.invalidMajorValue
        }
        self.decimalValue = decimalValue
    }

    init(hexString: String) throws {
        let cleaned = HexCodec.normalize(hexString, length: 4)
        guard let raw = Int(cleaned, radix: 16) else {
            throw BeaconButtonValidationError.invalidMajorValue
        }
        try self.init(decimalValue: raw & 0x3FFF)
    }

    private init(uncheckedDecimalValue: Int) {
        self.decimalValue = uncheckedDecimalValue
    }

    var hexString: String {
        HexCodec.uppercased(value: decimalValue, length: 4)
    }
}

struct BeaconMinorValue: Equatable, Hashable, Codable {
    let decimalValue: Int
    static let zero = BeaconMinorValue(uncheckedDecimalValue: 0)

    init(decimalValue: Int) throws {
        guard (0...65535).contains(decimalValue) else {
            throw BeaconButtonValidationError.invalidMinorValue
        }
        self.decimalValue = decimalValue
    }

    init(hexString: String) throws {
        let cleaned = HexCodec.normalize(hexString, length: 4)
        guard let raw = Int(cleaned, radix: 16) else {
            throw BeaconButtonValidationError.invalidMinorValue
        }
        try self.init(decimalValue: raw)
    }

    private init(uncheckedDecimalValue: Int) {
        self.decimalValue = uncheckedDecimalValue
    }

    var hexString: String {
        HexCodec.uppercased(value: decimalValue, length: 4)
    }
}
