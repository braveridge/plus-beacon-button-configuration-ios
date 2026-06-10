import Foundation
import SwiftUI

extension UInt8 {
    var data: Data {
        Data([self])
    }
    
    var string: String {
        String(self)
    }
    
    var hexString: String {
        String(format: "%02X", self)
    }
}

extension UInt16 {
    var data: Data {
        withUnsafeBytes(of: self.littleEndian) { Data($0) }
    }
    
    var string: String {
        String(self)
    }
    
    var hexString: String {
        String(format: "%04X", self)
    }
    
    var binaryString: String {
        let binaryString = String(self, radix: 2)
        return String(repeating: "0", count: 16 - binaryString.count) + binaryString
    }
}

extension UInt32 {
    var data: Data {
        withUnsafeBytes(of: self.littleEndian) { Data($0) }
    }
    
    var string: String {
        String(self)
    }
    
    var hexString: String {
        String(format: "%08X", self)
    }
}

extension Data {
    
    func littleEndianHexString(uppercase: Bool = true) -> String {
            let format = uppercase ? "%02X" : "%02x"
            return self.reversed().map { String(format: format, $0) }.joined()
        }
    
    func float32LE(at offset: Int) -> Float{
        guard offset + 4 <= count else { return .nan }
        let range = index(startIndex, offsetBy: offset) ..< index(startIndex, offsetBy: offset + 4)
        let value = self[range].withUnsafeBytes { raw -> UInt32 in
            raw.load(as: UInt32.self)
        }
        return Float(bitPattern: UInt32(littleEndian: value))
    }
    
    func toUInt32(isLittleEndian: Bool = true) -> UInt32? {
        guard self.count >= 4 else { return nil }
        let value = self.withUnsafeBytes { $0.load(as: UInt32.self) }
        return isLittleEndian ? value.littleEndian : value.bigEndian
    }
    
    func toUInt16(isLittleEndian: Bool = true) -> UInt16? {
        guard self.count >= 2 else { return nil }
        let value = self.withUnsafeBytes { $0.load(as: UInt16.self) }
        return isLittleEndian ? value.littleEndian : value.bigEndian
    }
    
    func toUInt8(isLittleEndian: Bool = true) -> UInt8? {
        guard self.count >= 1 else { return nil }
        let value = self.withUnsafeBytes { $0.load(as: UInt8.self) }
        return isLittleEndian ? value.littleEndian : value.bigEndian
    }
    
    
    func slice(from start: Int, length: Int) -> Data? {
        guard start >= 0 else { return nil }
        guard length >= 0 else { return nil }
        guard start + length <= count else { return nil }
        return subdata(in: start ..< start + length)
    }
    
    var hexString: String {
        map { String(format: "%02X", $0) }.joined()
    }
    
    var hexStringWithSpaces: String {
        map { String(format: "%02X", $0) }.joined(separator: " ")
    }
    
    var utf8String: String? {
        String(data: self, encoding: .utf8)
    }
    
    func toFloat32(isLittleEndian: Bool = true) -> Float? {
            guard count >= 4 else { return nil }

            let raw: UInt32

            if isLittleEndian {
                raw = UInt32(self[0])
                    | (UInt32(self[1]) << 8)
                    | (UInt32(self[2]) << 16)
                    | (UInt32(self[3]) << 24)
            } else {
                raw = (UInt32(self[0]) << 24)
                    | (UInt32(self[1]) << 16)
                    | (UInt32(self[2]) << 8)
                    | UInt32(self[3])
            }

            return Float(bitPattern: raw)
        }
}


extension Float {
    var string: String {
        String(self)
    }
}
