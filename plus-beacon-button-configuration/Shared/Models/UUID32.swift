import Foundation

struct UUID32: Equatable, Hashable, Codable {
    let rawValue: String
    static let zero = UUID32(uncheckedRawValue: String(repeating: "0", count: 32))

    init(_ rawValue: String) throws {
        let cleaned = rawValue
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "-", with: "")
            .lowercased()

        guard cleaned.count == 32, cleaned.allSatisfy(\.isHexDigit) else {
            throw BeaconButtonValidationError.invalidUUID32
        }

        self.rawValue = cleaned
    }

    private init(uncheckedRawValue: String) {
        self.rawValue = uncheckedRawValue
    }

    var hyphenated: String {
        [
            String(rawValue.prefix(8)),
            String(rawValue.dropFirst(8).prefix(4)),
            String(rawValue.dropFirst(12).prefix(4)),
            String(rawValue.dropFirst(16).prefix(4)),
            String(rawValue.dropFirst(20).prefix(12))
        ].joined(separator: "-").uppercased()
    }
}
