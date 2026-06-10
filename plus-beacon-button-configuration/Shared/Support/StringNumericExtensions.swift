import Foundation
import CoreBluetooth

extension Date{
    func toJapaneseDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH時mm分ss秒"
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.timeZone = TimeZone.current
        
        return formatter.string(from: self)
    }
    func fileNameTimestamp() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        return formatter.string(from: self)
    }
}



extension String {
    
    func decimalToLittleEndianHexString(byteCount: Int) -> String? {
            guard byteCount > 0 else { return nil }

            let decimal = self.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let value = UInt64(decimal) else { return nil }

            let maxValue = (1 << (byteCount * 8)) - 1
            guard value <= maxValue else { return nil }

            let hex = String(format: "%0\(byteCount * 2)X", value)

            let bytes = stride(from: 0, to: hex.count, by: 2).map { index -> String in
                let start = hex.index(hex.startIndex, offsetBy: index)
                let end = hex.index(start, offsetBy: 2)
                return String(hex[start..<end])
            }

            return bytes.reversed().joined()
        }
    
    func littleEndianHexString() -> String? {
            let hex = self.trimmingCharacters(in: .whitespacesAndNewlines)

            guard hex.count.isMultiple(of: 2) else { return nil }
            guard hex.allSatisfy({ $0.isHexDigit }) else { return nil }

            let bytes = stride(from: 0, to: hex.count, by: 2).map { index -> String in
                let start = hex.index(hex.startIndex, offsetBy: index)
                let end = hex.index(start, offsetBy: 2)
                return String(hex[start..<end])
            }

            return bytes.reversed().joined().uppercased()
        }
    
    func extractSegmentFromLittleEndian(_ count: Int) -> String {
        var hexPairs: [String] = []
        var index = self.startIndex
        while index < self.endIndex {
            let nextIndex = self.index(index, offsetBy: 2, limitedBy: self.endIndex) ?? self.endIndex
            hexPairs.append(String(self[index..<nextIndex]))
            index = nextIndex
        }
        
        let bigEndianPairs = hexPairs.reversed()
        let bigEndianString = bigEndianPairs.joined()

        if bigEndianString.count >= count {
            return String(bigEndianString.suffix(count))
        }
        
        return ""
    }
    
    func char(at position: Int) -> String?{
        guard position >= 0 && position < self.count else { return nil }
        let index = self.index(self.startIndex, offsetBy: position)
        return String(self[index])
    }
    
    func slice(from start: Int, length: Int) -> String? {
            guard start >= 0, length >= 0, start + length <= self.count else { return nil }
            let startIndex = self.index(self.startIndex, offsetBy: start)
            let endIndex = self.index(startIndex, offsetBy: length)
            return String(self[startIndex..<endIndex])
        }
    
    func hexToDecimalString() -> String{
        switch self.count {
        case 2:
            guard let unitValue = UInt8(self, radix: 16) else{
                return "Error"
            }
            let decimalValue = Int8(bitPattern: unitValue)
            return String(decimalValue)
        case 4:
            guard let unitValue = UInt16(self, radix: 16) else{
                return "Error"
            }
            let decimalValue = Int16(bitPattern: unitValue)
            return String(decimalValue)
        case 8:
            guard let unitValue = UInt32(self, radix: 16) else{
                return "Error"
            }
            let decimalValue = Int32(bitPattern: unitValue)
            return String(decimalValue)
        default:
            return self
        }
        
    }
    
    func hexToData() -> Data? {
            var data = Data(capacity: self.count / 2)
            
            // 正規表現で2文字ずつ分割して処理
            guard let regex = try? NSRegularExpression(pattern: "[0-9a-fA-F]{1,2}", options: .caseInsensitive) else {
                return nil
            }
            let range = NSRange(location: 0, length: self.utf16.count)
            
            regex.enumerateMatches(in: self, options: [], range: range) { match, _, _ in
                let byteRange = match!.range
                if let byteRange = Range(byteRange, in: self) {
                    let byteString = self[byteRange]
                    if let byte = UInt8(byteString, radix: 16) {
                        data.append(byte)
                    }
                }
            }
            
            guard data.count > 0 else { return nil }
            return data
        }
    
    func versionString() -> String{
        let text = self.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.count == 6 else { return "-" }
        func byte(at i: Int) -> UInt8? {
            let start = text.index(text.startIndex, offsetBy: i)
            let end   = text.index(start, offsetBy: 2)
            return UInt8(text[start..<end], radix: 16)
        }
        
        guard let major = byte(at: 0),
              let minor = byte(at: 2),
              let patch = byte(at: 4) else { return "-" }
        
        return "\(major).\(minor).\(patch)"
    }

    func firmwareVersionComponents() -> [Int]? {
        let normalized = self.versionString()
        guard normalized != "-" else { return nil }

        let parts = normalized.split(separator: ".").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return parts
    }

    func compareFirmwareVersion(to otherVersion: String) -> ComparisonResult? {
        guard let lhs = self.firmwareVersionComponents() else { return nil }

        let rhs = otherVersion
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: ".")
            .compactMap { Int($0) }
        guard rhs.count == 3 else { return nil }

        for (left, right) in zip(lhs, rhs) {
            if left < right { return .orderedAscending }
            if left > right { return .orderedDescending }
        }
        return .orderedSame
    }
    
    
    func toUInt32() -> UInt32? {
        let cleanedString = self.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "0x", with: "")
            .replacingOccurrences(of: "#", with: "")
        return UInt32(cleanedString, radix: 16)
    }
    
    func hexToDecimalString() -> String? {
            let hex = self
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "0x", with: "")
                .replacingOccurrences(of: "0X", with: "")

            guard !hex.isEmpty else { return nil }
            guard hex.allSatisfy({ $0.isHexDigit }) else { return nil }

            guard let value = UInt64(hex, radix: 16) else { return nil }
            return String(value)
        }
    
}


extension CBUUID {
    func prefixedString(length: Int = 32) -> String {
        let rawString = self.uuidString.replacingOccurrences(of: "-", with: "")
        let safeLength = min(max(0, length), rawString.count)
        return String(rawString.prefix(safeLength))
    }
}


extension Int{
    func bit(at index: Int) -> Int{
        precondition(index >= 0 && index < Int.bitWidth, "bit index out of bounds")
        return (self >> index) & 1
    }
    
    var binaryString: String{
        String(self, radix: 2)
    }
    

}
