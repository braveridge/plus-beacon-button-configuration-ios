import Foundation

extension BeaconButtonConfiguration {
    init(state: NFCBeaconState) {
        let firmwareRawValue = state.version
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\u{0000}", with: "")
        let firmwareDisplayValue = {
            let normalized = firmwareRawValue.versionString()
            if normalized != "-" { return normalized }
            return firmwareRawValue.isEmpty ? "-" : firmwareRawValue
        }()
        let slots = [
            BeaconSlotConfiguration(slotIndex: 0, identity: .fromRawStrings(uuid: state.beacon0.uuidString, major: state.beacon0.major, minor: state.beacon0.minor)),
            BeaconSlotConfiguration(slotIndex: 1, identity: .fromRawStrings(uuid: state.beacon1.uuidString, major: state.beacon1.major, minor: state.beacon1.minor)),
            BeaconSlotConfiguration(slotIndex: 2, identity: .fromRawStrings(uuid: state.beacon2.uuidString, major: state.beacon2.major, minor: state.beacon2.minor))
        ]

        self.init(
            deviceId: state.deviceId,
            firmwareVersion: firmwareDisplayValue,
            initStateText: state.initMainState,
            slots: slots,
            advertisingIntervalMilliseconds: Int(state.setting.interval) ?? 1000,
            bleMode: BeaconButtonBLEMode(nfcRawValue: state.setting.mode),
            advertisingTime: AdvertisingTimeOption(nfcRawValue: state.setting.time),
            txPower: TxPowerOption(nfcRawValue: state.setting.power)
        )
    }
}

extension NFCBeaconStore {
    func apply(tab: TABResponse) {
        update { state in
            state = tab.state
        }
    }

    func apply(configuration: BeaconButtonConfiguration) {
        update { state in
            state.beacon0.uuidString = configuration.slots[safe: 0]?.identity.uuid.rawValue ?? state.beacon0.uuidString
            state.beacon0.major = configuration.slots[safe: 0]?.identity.major.hexString ?? state.beacon0.major
            state.beacon0.minor = configuration.slots[safe: 0]?.identity.minor.hexString ?? state.beacon0.minor
            state.beacon1.uuidString = configuration.slots[safe: 1]?.identity.uuid.rawValue ?? state.beacon1.uuidString
            state.beacon1.major = configuration.slots[safe: 1]?.identity.major.hexString ?? state.beacon1.major
            state.beacon1.minor = configuration.slots[safe: 1]?.identity.minor.hexString ?? state.beacon1.minor
            state.beacon2.uuidString = configuration.slots[safe: 2]?.identity.uuid.rawValue ?? state.beacon2.uuidString
            state.beacon2.major = configuration.slots[safe: 2]?.identity.major.hexString ?? state.beacon2.major
            state.beacon2.minor = configuration.slots[safe: 2]?.identity.minor.hexString ?? state.beacon2.minor
            state.setting.interval = String(configuration.advertisingIntervalMilliseconds)
            state.setting.mode = configuration.bleMode.rawValue
            state.setting.time = configuration.advertisingTime.rawValue
            state.setting.power = configuration.txPower.rawValue
        }
    }
}

extension BeaconIdentity {
    static func fromRawStrings(uuid: String, major: String, minor: String) -> BeaconIdentity {
        let safeUUID = (try? UUID32(uuid.isEmpty ? UUID32.zero.rawValue : uuid)) ?? .zero
        let safeMajor = (try? BeaconMajorValue(hexString: major.isEmpty ? "0000" : major)) ?? .zero
        let safeMinor = (try? BeaconMinorValue(hexString: minor.isEmpty ? "0000" : minor)) ?? .zero
        return BeaconIdentity(uuid: safeUUID, major: safeMajor, minor: safeMinor)
    }
}

extension ConnectedBeaconDeviceSnapshot {
    init(connected: ConnectedPeripheral) {
        let slots = [
            BeaconSlotConfiguration(slotIndex: 0, identity: .fromRawStrings(uuid: connected.beaconServicece.beacon0uuid, major: connected.beaconServicece.beacon0major, minor: connected.beaconServicece.beacon0minor)),
            BeaconSlotConfiguration(slotIndex: 1, identity: .fromRawStrings(uuid: connected.beaconServicece.beacon1uuid, major: connected.beaconServicece.beacon1major, minor: connected.beaconServicece.beacon1minor)),
            BeaconSlotConfiguration(slotIndex: 2, identity: .fromRawStrings(uuid: connected.beaconServicece.beacon2uuid, major: connected.beaconServicece.beacon2major, minor: connected.beaconServicece.beacon2minor))
        ]

        self.init(
            name: connected.name ?? "Unknown",
            deviceId: connected.infoService.bvDeviceId,
            firmwareVersion: connected.infoService.fwVersion.versionString(),
            slots: slots,
            advertisingIntervalMilliseconds: Int(connected.beaconServicece.adInterval) ?? 0,
            bleModeText: connected.beaconServicece.bleMode,
            advertisingTimeText: connected.beaconServicece.adSendTime,
            txPowerText: connected.beaconServicece.txPower,
            measuredPowerText: connected.beaconServicece.measuredPower,
            batteryThresholdText: Self.batteryThresholdDisplayText(from: connected.beaconServicece.batteryThreshold)
        )
    }

    private static func batteryThresholdDisplayText(from rawValue: String) -> String {
        guard let intValue = Int(rawValue.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            return rawValue
        }
        return String(format: "%.1f", Double(intValue) * 0.1)
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
