import Foundation
import Combine

@MainActor
final class BluetoothViewModel: ObservableObject {
    struct SlotDraft: Identifiable {
        let slotIndex: Int
        var uuidText: String
        var majorDecimalText: String
        var minorDecimalText: String

        var id: Int { slotIndex }
        var title: String { "Beacon\(slotIndex)" }
    }

    @Published var statusMessage: String?
    @Published var slots: [SlotDraft] = []
    @Published var advertisingInterval: AdvertisingIntervalOption = .milliseconds1000
    @Published var bleMode: BeaconButtonBLEMode = .longRange
    @Published var advertisingTime: AdvertisingTimeOption = .seconds60
    @Published var txPower: TxPowerOption = .zero
    @Published var newPincode: String = ""
    @Published var hasPendingWrites: Bool = false
    @Published private(set) var candidates: [FoundBLEIBeaconCandidate] = []
    @Published private(set) var connectionState: BluetoothState = .idle
    @Published private(set) var connectedSnapshot: ConnectedBeaconDeviceSnapshot = .init(
        name: "Unknown",
        deviceId: "",
        firmwareVersion: "",
        slots: [],
        advertisingIntervalMilliseconds: 0,
        bleModeText: "",
        advertisingTimeText: "",
        txPowerText: "",
        measuredPowerText: "",
        batteryThresholdText: ""
    )

    private let repository = BluetoothRepository(gateway: BluetoothPlatformAdapter())
    private let bluetoothManager = BluetoothCentralManager.shared
    private let connectedDevice = ConnectedPeripheralStore.shared
    private let peripheralEventBridge = ConnectedPeripheralEventBridge.shared
    private let pincodeStore = CurrentPincodeStore.shared
    private var isScreenVisible = false
    private var cancellables = Set<AnyCancellable>()
    private lazy var writeUUIDUseCase = WriteBeaconSlotUUIDCharacteristicUseCase(repository: repository)
    private lazy var writeMajorUseCase = WriteBeaconSlotMajorCharacteristicUseCase(repository: repository)
    private lazy var writeMinorUseCase = WriteBeaconSlotMinorCharacteristicUseCase(repository: repository)
    private lazy var writeAdvertisingIntervalUseCase = WriteAdvertisingIntervalCharacteristicUseCase(repository: repository)
    private lazy var writeBLEModeUseCase = WriteBLEModeCharacteristicUseCase(repository: repository)
    private lazy var writeAdvertisingTimeUseCase = WriteAdvertisingTimeCharacteristicUseCase(repository: repository)
    private lazy var writeTxPowerUseCase = WriteTxPowerCharacteristicUseCase(repository: repository)
    private lazy var writeConnectedPincodeUseCase = WriteConnectedPincodeCharacteristicUseCase(repository: repository)

    init() {
        bindSources()
        refreshFromSources()
        refreshDraftsFromConnectedSnapshot()
    }

    func onAppear() {
        isScreenVisible = true
        startScan()
    }

    func onDisappear() {
        isScreenVisible = false
        stopScan()
        repository.disconnect()
        hasPendingWrites = false
    }

    var shouldAutoRestartScan: Bool {
        isScreenVisible
    }

    func startScan() {
        repository.startScan()
    }

    func stopScan() {
        repository.stopScan()
    }

    func connect(_ candidate: FoundBLEIBeaconCandidate) {
        stopScan()
        repository.connect(candidate: candidate, pincode: pincodeStore.currentPincode)
        statusMessage = "\(candidate.displayName) に接続を開始しました。"
    }

    func disconnect() {
        repository.disconnect()
        if isScreenVisible {
            startScan()
        }
        hasPendingWrites = false
    }

    func readConnectedConfiguration() {
        repository.refreshConnectedDevice()
        refreshDraftsFromConnectedSnapshot()
    }

    func readCharacteristic(_ field: ConnectedDeviceCharacteristic) {
        repository.readCharacteristic(field)
        statusMessage = "\(field.title) を読み込みました。"
    }

    func writeSlotUUID(slotIndex: Int) {
        guard let draft = slots[safe: slotIndex] else { return }
        let field: ConnectedDeviceCharacteristic = slotUUIDField(for: slotIndex)
        do {
            try writeUUIDUseCase.execute(uuid32: draft.uuidText, field: field)
            statusMessage = "\(field.title) を書き込みました。"
            hasPendingWrites = true
        } catch {
            statusMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func writeSlotMajor(slotIndex: Int) {
        guard let draft = slots[safe: slotIndex] else { return }
        let field: ConnectedDeviceCharacteristic = slotMajorField(for: slotIndex)
        do {
            try writeMajorUseCase.execute(decimalText: draft.majorDecimalText, field: field)
            statusMessage = "\(field.title) を書き込みました。"
            hasPendingWrites = true
        } catch {
            statusMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func writeSlotMinor(slotIndex: Int) {
        guard let draft = slots[safe: slotIndex] else { return }
        let field: ConnectedDeviceCharacteristic = slotMinorField(for: slotIndex)
        do {
            try writeMinorUseCase.execute(decimalText: draft.minorDecimalText, field: field)
            statusMessage = "\(field.title) を書き込みました。"
            hasPendingWrites = true
        } catch {
            statusMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func writeAdvertisingInterval() {
        do {
            try writeAdvertisingIntervalUseCase.execute(option: advertisingInterval)
            statusMessage = "Advertising Interval を書き込みました。"
            hasPendingWrites = true
        } catch {
            statusMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func writeBLEMode() {
        do {
            try writeBLEModeUseCase.execute(mode: bleMode)
            statusMessage = "BLE Mode を書き込みました。"
            hasPendingWrites = true
        } catch {
            statusMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func writeAdvertisingTime() {
        do {
            try writeAdvertisingTimeUseCase.execute(option: advertisingTime)
            statusMessage = "Advertising Time を書き込みました。"
            hasPendingWrites = true
        } catch {
            statusMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func writeTxPower() {
        do {
            try writeTxPowerUseCase.execute(option: txPower)
            statusMessage = "Tx Power を書き込みました。"
            hasPendingWrites = true
        } catch {
            statusMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func writeConnectedPincode() {
        do {
            try writeConnectedPincodeUseCase.execute(newPincode: newPincode)
            pincodeStore.update(newPincode)
            statusMessage = "接続中デバイスのPincodeを書き込みました。"
            hasPendingWrites = true
        } catch {
            statusMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func registerPendingChanges() {
        repository.registerConnectedConfiguration()
        hasPendingWrites = false
        statusMessage = "register characteristic を実行しました。変更内容を確定します。"
    }

    func refreshDraftsFromConnectedSnapshot() {
        let snapshot = connectedSnapshot
        slots = snapshot.slots.map {
            SlotDraft(
                slotIndex: $0.slotIndex,
                uuidText: $0.identity.uuid.rawValue,
                majorDecimalText: String($0.identity.major.decimalValue),
                minorDecimalText: String($0.identity.minor.decimalValue)
            )
        }
        advertisingInterval = AdvertisingIntervalOption(milliseconds: snapshot.advertisingIntervalMilliseconds)
        bleMode = BeaconButtonBLEMode(nfcRawValue: repository.connectedRawBLEMode)
        advertisingTime = AdvertisingTimeOption(nfcRawValue: repository.connectedRawAdvertisingTime)
        txPower = TxPowerOption(nfcRawValue: repository.connectedRawTxPower)
    }

    private func bindSources() {
        bluetoothManager.$bleIBeaconCandidates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshFromSources()
            }
            .store(in: &cancellables)

        bluetoothManager.$cbState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshFromSources()
            }
            .store(in: &cancellables)

        connectedDevice.$config
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshFromSources()
                self?.refreshDraftsFromConnectedSnapshot()
            }
            .store(in: &cancellables)

        peripheralEventBridge.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] value in
                if let value, !value.isEmpty {
                    self?.statusMessage = value
                }
            }
            .store(in: &cancellables)
    }

    private func refreshFromSources() {
        connectionState = repository.connectionState
        connectedSnapshot = repository.connectedSnapshot
        candidates = connectionState == .connected ? [] : repository.scanCandidates
    }

    private func slotUUIDField(for slotIndex: Int) -> ConnectedDeviceCharacteristic {
        switch slotIndex {
        case 0: return .beacon0UUID
        case 1: return .beacon1UUID
        default: return .beacon2UUID
        }
    }

    private func slotMajorField(for slotIndex: Int) -> ConnectedDeviceCharacteristic {
        switch slotIndex {
        case 0: return .beacon0Major
        case 1: return .beacon1Major
        default: return .beacon2Major
        }
    }

    private func slotMinorField(for slotIndex: Int) -> ConnectedDeviceCharacteristic {
        switch slotIndex {
        case 0: return .beacon0Minor
        case 1: return .beacon1Minor
        default: return .beacon2Minor
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
