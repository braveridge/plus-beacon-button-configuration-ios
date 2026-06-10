import Foundation

enum HexCodec {
    static func normalize(_ raw: String, length: Int) -> String {
        let filtered = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .filter(\.isHexDigit)
            .uppercased()
        let trimmed = String(filtered.suffix(length))
        if trimmed.count >= length { return trimmed }
        return String(repeating: "0", count: length - trimmed.count) + trimmed
    }

    static func uppercased(value: Int, length: Int) -> String {
        let hex = String(value, radix: 16).uppercased()
        if hex.count >= length { return String(hex.suffix(length)) }
        return String(repeating: "0", count: length - hex.count) + hex
    }
}
