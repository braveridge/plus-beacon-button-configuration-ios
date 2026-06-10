import Foundation
import CoreNFC

struct NDEFMessageFactory{
    func makeMessage(payload: String) -> NFCNDEFMessage {
        makeTextMessage(text: payload)
    }
    
    func makeTextMessage(text: String, lang: String = "en") -> NFCNDEFMessage{
        NFCNDEFMessage(records: [makeTextRecord(text: text, lang: lang)])
    }
    
    func makeTextRecord(text: String, lang: String = "en") -> NFCNDEFPayload{
        let textData = Data(text.utf8)
        let langData = Data(lang.utf8)
        
        var payload = Data()
        payload.append(UInt8(langData.count))
        payload.append(langData)
        payload.append(textData)
        
        return NFCNDEFPayload(
            format: .nfcWellKnown,
            type: Data([0x54]),
            identifier: Data(),
            payload: payload)
    }
    
    
    func estimatedSize(of message: NFCNDEFMessage) -> Int{
        message.records.reduce(0) { partial, record in
            partial + record.payload.count + record.type.count + record.identifier.count + 3
        }
    }
}
