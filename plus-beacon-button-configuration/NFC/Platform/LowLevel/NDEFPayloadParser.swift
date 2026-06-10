import Foundation
import CoreNFC

struct NDEFPayloadParser{
    func parse(message: NFCNDEFMessage) -> [ParsedNDEFRecord]{
        message.records.compactMap(parse(record:))
    }
    
    func parse(record: NFCNDEFPayload) -> ParsedNDEFRecord? {
        guard record.typeNameFormat == .nfcWellKnown else { return nil }
        if record.type == Data([0x54]) {
            return parseText(record: record)
        }
        return nil
    }
    
    func parseText(record: NFCNDEFPayload) -> ParsedNDEFRecord? {
        guard record.payload.count >= 1 else { return nil }
        
        let status = record.payload[0]
        let langLength = Int(status & 0x3F)
        
        guard record.payload.count >= 1 + langLength else { return nil }
        let textData = record.payload.dropFirst(1 + langLength)
        guard let text = String(data: textData, encoding: .utf8) else { return nil }
        return ParsedNDEFRecord(kind: .text, value: text)
    }
}
