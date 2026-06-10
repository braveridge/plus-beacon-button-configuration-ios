import Foundation

@MainActor
final class NFCResponseInterpreter{
    private let store: NFCBeaconStore = .shared

    func interpret(records: [ParsedNDEFRecord], uuidList: inout [UUID]) -> NFCResponseInterpretation {
        var result = NFCResponseInterpretation()
        
        for record in records {
            guard record.kind == .text else { continue }
            let raw = record.value
            let value = raw.split(separator: "=", maxSplits: 1).last.map(String.init) ?? ""
            let param = raw.split(separator: "=",maxSplits: 1).first.map(String.init) ?? ""
            
            let partial = interpret(param: param, value: value, uuidList: &uuidList)
            if partial.responseMessage != nil{
                result.responseMessage = partial.responseMessage
            }
            if partial.commandResponse != nil {
                result.commandResponse = partial.commandResponse
            }
            if partial.touchedFileUUID != nil{
                result.touchedFileUUID = partial.touchedFileUUID
            }
        }
        return result
    }
    
    
    
    private func interpret(param: String, value: String, uuidList: inout [UUID]) -> NFCResponseInterpretation{
        var result = NFCResponseInterpretation()
        
        switch param {
        case "TAB":
            let tab = makeTABResponse(rawValue: value)
            persist(tabResponse: tab, uuidList: &uuidList)
            result.commandResponse = .tab(tab)
            result.responseMessage = tab.message
        case "TRR":
            let trr = TRRResponse(rawValue: value)
            result.commandResponse = .trr(trr)
            result.responseMessage = trr.message
        default:
            break
        }
        return result
    }
    
    private func makeTABResponse(rawValue: String) -> TABResponse {
        let initMainState:String = switch pickField(rawValue, index: 15) ?? ""{
        case "0":
            "初期化中"
        case "1":
            "停止中"
        case "2":
            "動作中"
        default:
            "不明"
        }

        let state = NFCBeaconState(
            deviceId: pickField(rawValue, index: 0) ?? "-",
            version: pickField(rawValue, index: 14) ?? "-",
            initMainState: initMainState,
            setting: NFCBasicInfo(
                interval: pickField(rawValue, index: 10) ?? "-",
                mode: pickField(rawValue, index: 11) ?? "-",
                time: pickField(rawValue, index: 12) ?? "-",
                power: pickField(rawValue, index: 13) ?? "-"
            ),
            beacon0: NFCBeaconInfo(
                uuid: makeUUID(from: pickField(rawValue, index: 1) ?? ""),
                uuidString: pickField(rawValue, index: 1) ?? "-",
                major: pickField(rawValue, index: 2) ?? "-",
                minor: pickField(rawValue, index: 3) ?? "-"
            ),
            beacon1: NFCBeaconInfo(
                uuid: makeUUID(from: pickField(rawValue, index: 4) ?? ""),
                uuidString: pickField(rawValue, index: 4) ?? "-",
                major: pickField(rawValue, index: 5) ?? "-",
                minor: pickField(rawValue, index: 6) ?? "-"
            ),
            beacon2: NFCBeaconInfo(
                uuid: makeUUID(from: pickField(rawValue, index: 7) ?? ""),
                uuidString: pickField(rawValue, index: 7) ?? "-",
                major: pickField(rawValue, index: 8) ?? "-",
                minor: pickField(rawValue, index: 9) ?? "-"
            )
        )

        let uuids = [state.beacon0.uuid, state.beacon1.uuid, state.beacon2.uuid].compactMap(\.self)
        return TABResponse(
            rawValue: rawValue,
            state: state,
            configuration: BeaconButtonConfiguration(state: state),
            beaconUUIDs: uuids
        )
    }

    private func persist(tabResponse: TABResponse, uuidList: inout [UUID]) {
        let tab = tabResponse
        store.apply(tab: tab)
        for uuid in tab.beaconUUIDs where !uuidList.contains(uuid) {
            uuidList.append(uuid)
        }
    }

    private func makeUUID(from raw: String) -> UUID? {
        guard let cleaned = makeUUIDString(from: raw) else {
            return nil
        }
        return UUID(uuidString: cleaned)
    }

    func updateAll(rawValue: String, uuidList: inout [UUID]){
        let tab = makeTABResponse(rawValue: rawValue)
        persist(tabResponse: tab, uuidList: &uuidList)
    }


    private func pickField(_ raw: String, index: Int) -> String?{
        let cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = cleaned.split(separator: ",", omittingEmptySubsequences: false)
        guard parts.indices.contains(index) else { return nil }
        return parts[index]
            .replacingOccurrences(of: "\u{0000}", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func makeUUIDString(from raw: String) -> String? {
        let hex = raw.components(separatedBy: "\0").first ?? ""
        guard hex.count == 32 else { return nil }
        
        return [
            String(hex.prefix(8)),
            String(hex.dropFirst(8).prefix(4)),
            String(hex.dropFirst(12).prefix(4)),
            String(hex.dropFirst(16).prefix(4)),
            String(hex.dropFirst(20).prefix(12))
        ].joined(separator: "-")
    }
}
