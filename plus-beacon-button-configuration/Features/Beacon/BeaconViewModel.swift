import Foundation
import SwiftUI
import CoreLocation
import Combine

@MainActor
final class BeaconViewModel: ObservableObject {
    struct DetectedBeaconRow: Identifiable {
        let beacon: DiscoveredIBeacon
        let registration: RegisteredBeacon?

        var id: String { beacon.id }
        var displayName: String { registration?.name ?? "未登録" }
        var identityText: String {
            "uuid:\(beacon.uuid.uuidString.uppercased())\nmajor:\(beacon.identityMajorDecimalString)\nminor:\(beacon.minorDecimalString)"
        }
        var proximityText: String {
            switch beacon.proximity {
            case .immediate: return "Immediate"
            case .near: return "Near"
            case .far: return "Far"
            case .unknown: return "Unknown"
            @unknown default: return "Unknown"
            }
        }
    }

    @Published var statusMessage: String?
    @Published var editingNames: [UUID: String] = [:]
    @Published private(set) var registrations: [RegisteredBeacon] = []
    @Published private(set) var detectedRows: [DetectedBeaconRow] = []

    private let registrationStore = RegisteredBeaconStore.shared
    private let nfcRepository = NFCRepository(gateway: NFCPlatformAdapter())
    private let beaconRepository = BeaconRepository(gateway: BeaconPlatformAdapter())
    private let pincodeStore = CurrentPincodeStore.shared
    private let registerUseCase: RegisterBeaconsFromNFCUseCase
    private let startRangingUseCase: StartRangingRegisteredBeaconsUseCase
    private let stopRangingUseCase: StopRangingRegisteredBeaconsUseCase
    private var refreshTask: Task<Void, Never>?
    private var nfcRefreshTask: Task<Void, Never>?
    private var cancellables = Set<AnyCancellable>()

    init() {
        registerUseCase = RegisterBeaconsFromNFCUseCase(repository: nfcRepository, registrationStore: registrationStore)
        startRangingUseCase = StartRangingRegisteredBeaconsUseCase(repository: beaconRepository, registrationStore: registrationStore)
        stopRangingUseCase = StopRangingRegisteredBeaconsUseCase(repository: beaconRepository)
        bindSources()
        refreshRegistrations()
    }

    var isScanning: Bool { beaconRepository.isScanning }
    var authorizationStatus: CLAuthorizationStatus { beaconRepository.authorizationStatus }

    func onAppear() {
        refreshDetectedRows()
    }

    func onDisappear() {
        nfcRefreshTask?.cancel()
        stopScan()
    }

    func beginRegistrationRead() {
        nfcRepository.resetTransientState()
        registerUseCase.beginRead(pincode: pincodeStore.currentPincode)
        statusMessage = "NFCタグに iPhone をかざしてください。"
        observeNFCReadResult()
    }

    func startScan() {
        guard !registrations.isEmpty else {
            statusMessage = "登録済み Beacon がありません。先にNFCで登録してください。"
            return
        }
        startRangingUseCase.execute()
        refreshDetectedRows()
        startRefreshingDetectedRows()
    }

    func stopScan() {
        stopRangingUseCase.execute()
        refreshTask?.cancel()
        refreshDetectedRows()
    }

    func rename(_ registration: RegisteredBeacon) {
        let proposed = editingNames[registration.id, default: registration.name]
        registrationStore.rename(registration, name: proposed)
        refreshRegistrations()
    }

    func hasPendingNameChange(for registration: RegisteredBeacon) -> Bool {
        editingNames[registration.id, default: registration.name]
            .trimmingCharacters(in: .whitespacesAndNewlines) != registration.name
    }

    func remove(_ registration: RegisteredBeacon) {
        registrationStore.remove(registration)
        refreshRegistrations()
    }

    func syncFromNFCResponse() {
        if let error = nfcRepository.latestErrorMessage, !error.isEmpty {
            statusMessage = error
        } else if let success = nfcRepository.latestSuccessMessage, !success.isEmpty {
            statusMessage = success
        }
    }

    func refreshDetectedRows() {
        detectedRows = beaconRepository.detectedBeacons.map { beacon in
            let identity = BeaconIdentity.fromRawStrings(
                uuid: beacon.uuid.uuidString.replacingOccurrences(of: "-", with: ""),
                major: beacon.identityMajorHexString,
                minor: beacon.minorHexString
            )
            let registration = registrations.first(where: { $0.identity == identity })
            return DetectedBeaconRow(beacon: beacon, registration: registration)
        }
        .sorted {
            if ($0.registration != nil) != ($1.registration != nil) {
                return $0.registration != nil
            }
            if $0.beacon.lastSeen != $1.beacon.lastSeen {
                return $0.beacon.lastSeen > $1.beacon.lastSeen
            }
            return $0.beacon.rssi > $1.beacon.rssi
        }
    }

    private func refreshRegistrations() {
        registrations = registrationStore.items
        editingNames = Dictionary(uniqueKeysWithValues: registrations.map { ($0.id, $0.name) })
        refreshDetectedRows()
    }

    private func bindSources() {
        registrationStore.$items
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshRegistrations()
            }
            .store(in: &cancellables)

        CoreLocationBeaconRanger.shared.$beacons
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshDetectedRows()
            }
            .store(in: &cancellables)
    }

    private func startRefreshingDetectedRows() {
        refreshTask?.cancel()
        refreshTask = Task { @MainActor in
            while !Task.isCancelled {
                refreshDetectedRows()
                try? await Task.sleep(for: .milliseconds(500))
            }
        }
    }

    private func observeNFCReadResult() {
        nfcRefreshTask?.cancel()
        let startedAt = nfcRepository.lastReadSucceededAt
        let initialError = nfcRepository.latestErrorMessage
        nfcRefreshTask = Task { @MainActor in
            for _ in 0..<40 {
                try? await Task.sleep(for: .milliseconds(200))
                if nfcRepository.lastReadSucceededAt != startedAt {
                    registerUseCase.commitLatestReadToRegistrations()
                    refreshRegistrations()
                    statusMessage = nfcRepository.latestSuccessMessage ?? "Beacon0〜2 を登録一覧へ反映しました。"
                    break
                }
                if nfcRepository.latestErrorMessage != initialError,
                   let error = nfcRepository.latestErrorMessage,
                   !error.isEmpty {
                    statusMessage = error
                    break
                }
            }
        }
    }
}
