import Foundation

struct NFCResponse: Identifiable, Equatable{
    let id = UUID()
    let param: String
    let value: String
}

struct ParsedNDEFRecord: Equatable{
    let kind: Kind
    let value: String
    
    enum Kind: Equatable{
        case text
        case url
    }
}

struct NFCResponseInterpretation: Equatable{
    var responseMessage: String?
    var commandResponse: NFCCommandResponse?
    var touchedFileUUID: String?
}

enum NFCCommandResponse: Equatable {
    case tab(TABResponse)
    case trr(TRRResponse)
}

struct TABResponse: Equatable {
    let rawValue: String
    let state: NFCBeaconState
    let configuration: BeaconButtonConfiguration
    let beaconUUIDs: [UUID]

    var message: String {
        "NFC設定を読み込みました"
    }
}

struct TRRResponse: Equatable {
    let rawValue: String
    let result: Result

    enum Result: Equatable {
        case success
        case unknownCommandError
        case pincodeOrSettingfailError
        case unknown(String)
    }

    var isSuccess: Bool {
        result == .success
    }

    var message: String {
        switch result {
        case .success:
            return "NFCコマンドが成功しました"
        case .unknownCommandError:
            return "NFCコマンドが失敗しました(不明なコマンド)"
        case .pincodeOrSettingfailError:
            return "NFCコマンドが失敗しました(PINコード認証失敗/設定失敗)"
        case .unknown:
            return "NFCコマンドが失敗しました(原因不明)"
        }
    }

    init(rawValue: String) {
        let code = rawValue
            .replacingOccurrences(of: "\u{0000}", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        self.rawValue = code
        switch code {
        case "0":
            result = .success
        case "1":
            result = .unknownCommandError
        case "2":
            result = .pincodeOrSettingfailError
        default:
            result = .unknown(code)
        }
    }
}
