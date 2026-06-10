import Foundation
import CoreNFC
import Combine

private final class NFCNDEFTagBox: @unchecked Sendable {
    let tag: any NFCNDEFTag

    init(_ tag: any NFCNDEFTag) {
        self.tag = tag
    }
}

private struct NFCNDEFMessageBox: @unchecked Sendable {
    let message: NFCNDEFMessage
}

@MainActor
final class NFCManager: NSObject, ObservableObject{
    static let shared = NFCManager()
    
    @Published var response: String?
    @Published var errorMessage: String?
    @Published var nfcResponse: NFCResponse?
    @Published var commandResponse: NFCCommandResponse?
    @Published var lastReadSucceededAt: Date?
    
    @Published var uuidList: [UUID] = []
    
    @Published private(set) var operation: NFCOperation = .idle
    
    private let store: NFCBeaconStore = .shared
    private let messageFactory: NDEFMessageFactory = NDEFMessageFactory()
    private let payloadParser: NDEFPayloadParser = NDEFPayloadParser()
    private let responseInterpreter: NFCResponseInterpreter =  NFCResponseInterpreter()
    private var session: NFCNDEFReaderSession?
    
    var isBusy: Bool {
        operation != .idle
    }
    
    func resetUUIDList(){
        uuidList.removeAll()
    }
    
    func beginCommand(payload: String){
        errorMessage = nil
        operation = .command(payload: payload)
        beginSession()
    }
    
    func beginWriteAll(payload: String){
        errorMessage = nil
        guard validateWriteField() else { return }
        operation = .command(payload: payload)
        beginSession()
    }
    
    func resetTransientState(){
        response = nil
        errorMessage = nil
        commandResponse = nil
    }
    
    private func beginSession(){
        guard NFCNDEFReaderSession.readingAvailable else{
            errorMessage = "この端末ではNFCを利用できません"
            return
        }
        resetTransientState()
        
        let session = NFCNDEFReaderSession(
            delegate: self,
            queue: .main,
            invalidateAfterFirstRead: false)
        session.alertMessage = operation.alerttMessage
        self.session = session
        session.begin()
    }
    
    private func validateWriteField() -> Bool{
        errorMessage = nil
        let field = [
            store.state.beacon0.uuidString, store.state.beacon1.uuidString, store.state.beacon2.uuidString
        ]
        guard !field.contains(where: {$0.isEmpty}) else {
            errorMessage = "空の項目があると書き込みできません"
            return false
        }
        return true
    }
    
    func handleRead(message: NFCNDEFMessage){
        let record = payloadParser.parse(message: message)
        let result = responseInterpreter.interpret(records: record, uuidList: &uuidList)
        commandResponse = result.commandResponse
        if let responseMessage = result.responseMessage {
            response = responseMessage
        }
        lastReadSucceededAt = Date()
    }
    
    func handleNDEFWriteSucceededAndWaitForCommandResponse(){
        operation = .reading
        session?.alertMessage = "コマンドを書き込みました。レスポンスを読み取ります。"
        session?.restartPolling()
    }
}



extension NFCManager: NFCNDEFReaderSessionDelegate{
    nonisolated func readerSessionDidBecomeActive(_ session: NFCNDEFReaderSession) {
    }
    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
    }
    
    nonisolated func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: any Error) {
        DispatchQueue.main.async { [weak self] in
            self?.session = nil
        }
    }
    
    func readerSession(_ session: NFCNDEFReaderSession, didDetect tags: [any NFCNDEFTag]) {
        guard let tag = tags.first else { return }
        let tagBox = NFCNDEFTagBox(tag)
        session.connect(to: tag) { [weak self] error in
            guard let self else { return }

            DispatchQueue.main.async {
                if let error{
                    self.errorMessage = error.localizedDescription
                    self.session?.invalidate(errorMessage: "接続失敗")
                    return
                }
                switch self.operation{
                case .reading:
                    self.readNDEF(from: tagBox.tag)
                case .command:
                    self.writeCurrentOperation(to: tagBox.tag)
                case .idle:
                    self.session?.invalidate()
                }
            }
        }
    }
    
    @MainActor
    private func readNDEF(from tag: NFCNDEFTag) {
        tag .readNDEF { [weak self] message, error in
            guard let self else { return }
            DispatchQueue.main.async {
                if let error{
                    self.errorMessage = error.localizedDescription
                    self.session?.invalidate(errorMessage: "読み込み失敗")
                    return
                }
                guard let message else {
                    self.errorMessage = "NDEFメッセージなし"
                    self.session?.invalidate(errorMessage: "NDEFメッセージなし")
                    return
                }
                self.handleRead(message: message)
                self.session?.invalidate()
            }
        }
    }
    
    @MainActor
    private func writeCurrentOperation(to tag: NFCNDEFTag){
        guard case .command(let payload) = operation else {
            errorMessage = "書き込みメッセージ作成に失敗しました"
            return
        }
        let message = messageFactory.makeMessage(payload: payload)
        let messageBox = NFCNDEFMessageBox(message: message)
        let tagBox = NFCNDEFTagBox(tag)
        tag.queryNDEFStatus{ [weak self] status, capacity, error in
            guard let self else { return }
            DispatchQueue.main.async {
                if let error{
                    self.errorMessage = error.localizedDescription
                    self.session?.invalidate(errorMessage: "Tagの準備ができていません")
                    return
                }
                guard status == .readWrite else {
                    self.errorMessage = "書き込みができません"
                    self.session?.invalidate(errorMessage: "書き込みができません")
                    return
                }
                let size = self.messageFactory.estimatedSize(of: messageBox.message)
                guard size <= capacity else {
                    self.errorMessage = "Payloadが大きすぎます\(size) / \(capacity)"
                    self.session?.invalidate(errorMessage: "Payloadが大きすぎます\(size) / \(capacity)")
                    return
                }
                tagBox.tag.writeNDEF(messageBox.message){ [weak self] error in
                    guard let self else { return }
                    DispatchQueue.main.async {
                        if let error{
                            self.errorMessage = error.localizedDescription
                            self.session?.invalidate(errorMessage: "書き込み失敗")
                            return
                        }
                        self.handleNDEFWriteSucceededAndWaitForCommandResponse()
                    }
                }
            }
        }
    }
    
    
    
}
