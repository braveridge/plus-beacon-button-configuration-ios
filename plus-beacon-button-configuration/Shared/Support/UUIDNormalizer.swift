import Foundation

enum UUIDNormalizer{
    static let fallback = UUID(uuidString: "BB192440-9E4F-497D-8ACE-7B2BA67CC2FE")!
    
    static func nomalizeUUID(_ raw: String) -> UUID{
        UUID(uuidString: nomalizeString(raw)) ?? fallback
    }
    
    static func nomalizeString(_ raw: String) -> String{
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count == 36, trimmed.contains("-"){
            return trimmed
        }
        
        let hexOnly = trimmed.filter { $0.isHexDigit }
        
        guard hexOnly.count == 32 else { return "" }
        
        let i0 = hexOnly.startIndex
        let i8 = hexOnly.index(i0, offsetBy: 8)
        let i12 = hexOnly.index(i0, offsetBy: 12)
        let i16 = hexOnly.index(i0, offsetBy: 16)
        let i20 = hexOnly.index(i0, offsetBy: 20)
        
        return "\(hexOnly[i0..<i8])-\(hexOnly[i8..<i12])-\(hexOnly[i12..<i16])-\(hexOnly[i16..<i20])-\(hexOnly[i20...])"
    }
}
