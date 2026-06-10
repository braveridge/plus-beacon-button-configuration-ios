import Foundation
import SwiftUI
import Combine

@MainActor
final class NFCViewModel: ObservableObject {
    struct SlotDraft: Identifiable {
        let slotIndex: Int
        var uuidText: String
        var majorDecimalText: String
        var minorDecimalText: String

        var id: Int { slotIndex }
        var title: String { "Beacon\(slotIndex)" }
    }

    @Published var newPincode: String = ""
    @Published var deviceId: String = "-"
    @Published var firmwareVersion: String = "-"
    @Published var initStateText: String = "-"
    @Published var slots: [SlotDraft] = []
    @Published var advertisingInterval: AdvertisingIntervalOption = .milliseconds1000
    @Published var bleMode: BeaconButtonBLEMode = .longRange
    @Published var advertisingTime: AdvertisingTimeOption = .seconds60
    @Published var txPower: TxPowerOption = .zero
    @Published var message: String?
    @Published var showPincodePrompt: Bool = false

    private let repository = NFCRepository(gateway: NFCPlatformAdapter())
    private let pincodeStore = CurrentPincodeStore.shared
    private lazy var readUseCase = RABUseCase(repository: repository)
    private lazy var writeUseCase = WABUseCase(repository: repository)
    private lazy var startAdvertisingUseCase = WSSUseCase(repository: repository)
    private lazy var stopAdvertisingUseCase = WSEUseCase(repository: repository)
    private lazy var changePincodeUseCase = WPCUseCase(repository: repository)
    private var refreshTask: Task<Void, Never>?
    private var lastPresentedGatewayMessage: String?
    private var pendingPincodeUpdate: String?

    func onAppear() {
        refreshFromStore()
    }

    func onDisappear() {
        refreshTask?.cancel()
    }

    func refreshFromStore() {
        let configuration = repository.currentConfiguration()
        let rawSlots = repository.currentRawSlotValues()
        deviceId = configuration.deviceId.isEmpty ? "-" : configuration.deviceId
        firmwareVersion = configuration.firmwareVersion.isEmpty ? "-" : configuration.firmwareVersion
        initStateText = configuration.initStateText.isEmpty ? "-" : configuration.initStateText
        advertisingInterval = AdvertisingIntervalOption(milliseconds: configuration.advertisingIntervalMilliseconds)
        bleMode = configuration.bleMode
        advertisingTime = configuration.advertisingTime
        txPower = configuration.txPower
        slots = configuration.slots.map { slot in
            let rawSlot = rawSlots[safe: slot.slotIndex]
            return SlotDraft(
                slotIndex: slot.slotIndex,
                uuidText: rawSlot?.uuidText.isEmpty == false ? slot.identity.uuid.rawValue : "",
                majorDecimalText: Self.decimalText(fromHex: rawSlot?.majorText ?? "", major: true),
                minorDecimalText: Self.decimalText(fromHex: rawSlot?.minorText ?? "", major: false)
            )
        }
    }

    func readCurrentConfiguration() {
        prepareForNewNFCOperation()
        readUseCase.execute(pincode: pincodeStore.currentPincode)
        observeNFCStateChanges()
    }

    func writeCurrentConfiguration() {
        do {
            let configuration = try makeConfiguration()
            prepareForNewNFCOperation()
            writeUseCase.execute(configuration: configuration, pincode: pincodeStore.currentPincode)
            observeNFCStateChanges()
        } catch {
            message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func startAdvertising() {
        prepareForNewNFCOperation()
        startAdvertisingUseCase.execute(pincode: pincodeStore.currentPincode)
        observeNFCStateChanges()
    }

    func stopAdvertising() {
        prepareForNewNFCOperation()
        stopAdvertisingUseCase.execute(pincode: pincodeStore.currentPincode)
        observeNFCStateChanges()
    }

    func changePincode() {
        let trimmedCurrent = pincodeStore.currentPincode.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNew = newPincode.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedCurrent.count == 8, trimmedCurrent.allSatisfy(\.isHexDigit) else {
            message = "現在のPincodeは16進数8桁で入力してください。"
            return
        }
        guard trimmedNew.count == 8, trimmedNew.allSatisfy(\.isHexDigit) else {
            message = "新しいPincodeは16進数8桁で入力してください。"
            return
        }

        prepareForNewNFCOperation()
        changePincodeUseCase.execute(currentPincode: trimmedCurrent.uppercased(), newPincode: trimmedNew.uppercased())
        pendingPincodeUpdate = trimmedNew
        observeNFCStateChanges()
    }

    func syncNFCResponse() {
        if let error = repository.latestErrorMessage, !error.isEmpty, error != lastPresentedGatewayMessage {
            message = error
            lastPresentedGatewayMessage = error
        } else if let success = repository.latestSuccessMessage, !success.isEmpty, success != lastPresentedGatewayMessage {
            message = success
            lastPresentedGatewayMessage = success
        }
        applyCompletedCommandResponse()
        refreshFromStore()
    }

    private func makeConfiguration() throws -> BeaconButtonConfiguration {
        let builtSlots = try slots.map { slot in
            let uuid = try UUID32(slot.uuidText)
            let major = try BeaconMajorValue(decimalValue: Int(slot.majorDecimalText) ?? -1)
            let minor = try BeaconMinorValue(decimalValue: Int(slot.minorDecimalText) ?? -1)
            return BeaconSlotConfiguration(slotIndex: slot.slotIndex, identity: BeaconIdentity(uuid: uuid, major: major, minor: minor))
        }

        return BeaconButtonConfiguration(
            deviceId: deviceId,
            firmwareVersion: firmwareVersion,
            initStateText: initStateText,
            slots: builtSlots,
            advertisingIntervalMilliseconds: advertisingInterval.milliseconds,
            bleMode: bleMode,
            advertisingTime: advertisingTime,
            txPower: txPower
        )
    }

    private static func decimalText(fromHex hex: String, major: Bool) -> String {
        let trimmed = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        if major {
            return String((try? BeaconMajorValue(hexString: trimmed))?.decimalValue ?? 0)
        }
        return String((try? BeaconMinorValue(hexString: trimmed))?.decimalValue ?? 0)
    }

    private func observeNFCStateChanges() {
        refreshTask?.cancel()
        let startedAt = repository.lastReadSucceededAt
        let initialError = repository.latestErrorMessage
        refreshTask = Task { @MainActor in
            for _ in 0..<40 {
                try? await Task.sleep(for: .milliseconds(200))
                if repository.lastReadSucceededAt != startedAt {
                    refreshFromStore()
                    applyCompletedCommandResponse()
                    if let success = repository.latestSuccessMessage, !success.isEmpty {
                        message = success
                        lastPresentedGatewayMessage = success
                    }
                    break
                }
                if repository.latestErrorMessage != initialError,
                   let error = repository.latestErrorMessage,
                   !error.isEmpty {
                    message = error
                    lastPresentedGatewayMessage = error
                    refreshFromStore()
                    break
                }
            }
        }
    }

    private func prepareForNewNFCOperation() {
        refreshTask?.cancel()
        lastPresentedGatewayMessage = nil
        pendingPincodeUpdate = nil
        message = nil
        repository.resetTransientState()
    }

    private func applyCompletedCommandResponse() {
        guard case .trr(let trr) = repository.latestCommandResponse,
              trr.isSuccess,
              let pendingPincodeUpdate else {
            return
        }

        pincodeStore.update(pendingPincodeUpdate)
        self.pendingPincodeUpdate = nil
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
