import SwiftUI

struct BluetoothView: View {
    @StateObject private var viewModel = BluetoothViewModel()
    @StateObject private var pincodeStore = CurrentPincodeStore.shared
    @State private var showRegisterAlert = false

    var body: some View {
        Form {
            commandSection
            if viewModel.connectionState != .connected {
                candidatesSection
            }
            connectedSection
            if viewModel.connectionState == .connected {
                registerSection
                characteristicSections
            }
        }
        .scrollDismissesKeyboard(.immediately)
        .navigationTitle("Bluetooth® LE接続")
        .navigationBarTitleDisplayMode(.inline)
        .alert("メッセージ", isPresented: Binding(
            get: { viewModel.statusMessage != nil },
            set: { newValue in
                if !newValue { viewModel.statusMessage = nil }
            }
        )) {
            Button("OK", role: .cancel) {
                viewModel.statusMessage = nil
            }
        } message: {
            Text(viewModel.statusMessage ?? "")
        }
        .alert("変更内容を確定しますか？", isPresented: $showRegisterAlert) {
            Button("確定する", role: .destructive) {
                viewModel.registerPendingChanges()
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("この動作を確定すると書き込んだ値の反映のためにビーコンが再起動するため、接続が切断されます")
        }
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
        .onChange(of: viewModel.connectionState) { state in
            if state == .connected {
                viewModel.readConnectedConfiguration()
                viewModel.refreshDraftsFromConnectedSnapshot()
            } else if state == .idle, viewModel.shouldAutoRestartScan {
                viewModel.startScan()
            }
        }
        .onChange(of: viewModel.connectedSnapshot) { _ in
            viewModel.refreshDraftsFromConnectedSnapshot()
        }
    }

    private var commandSection: some View {
        Section("操作") {
            HStack {
                Text("Pincode")
                Spacer()
                Text(pincodeStore.currentPincode)
                    .foregroundStyle(.secondary)
            }

            HStack {
                Text("接続状態")
                Spacer()
                Text(connectionStateText(viewModel.connectionState))
                    .foregroundStyle(.secondary)
            }

            if viewModel.connectionState == .connected {
                Button("切断") {
                    viewModel.disconnect()
                }
            } else {
                Button("再スキャン") {
                    viewModel.startScan()
                }
            }
        }
    }

    private var candidatesSection: some View {
        Section("接続候補(RSSI順)") {
            if viewModel.candidates.isEmpty {
                Text("接続候補はまだ見つかっていません。")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.candidates.prefix(10)) { candidate in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack{
                            Text(candidate.displayName)
                            Spacer()
                            Text("RSSI \(candidate.rssi)")
                        }
                            .font(.headline)
                        
                        if let beaconIdentityDisplayText = candidate.beaconIdentityDisplayText {
                            Text(beaconIdentityDisplayText)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Button("接続") {
                            viewModel.connect(candidate)
                        }
                        .disabled(viewModel.connectionState == .connecting)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private var connectedSection: some View {
        Section("基本情報") {
            if viewModel.connectionState != .connected {
                Text("まだ接続されていません。")
                    .foregroundStyle(.secondary)
            } else {
                keyValueRow("Name", value: viewModel.connectedSnapshot.name)
                keyValueRow("Device ID", value: viewModel.connectedSnapshot.deviceId)
                keyValueRow("FW Version", value: viewModel.connectedSnapshot.firmwareVersion)
                keyValueRow("Mode", value: viewModel.connectedSnapshot.bleModeText)
                keyValueRow("Measured Power", value: viewModel.connectedSnapshot.measuredPowerText)
                keyValueRow("Battery Threshold", value: "\(viewModel.connectedSnapshot.batteryThresholdText)v")
            }
        }
    }

    private var characteristicSections: some View {
        Group {

            Section("Advertising Interval") {
                characteristicPickerEditor(
                    currentValue: "\(viewModel.connectedSnapshot.advertisingIntervalMilliseconds)ms",
                    onRead: { viewModel.readCharacteristic(.advertisingInterval) }
                ) {
                    Picker("設定値", selection: $viewModel.advertisingInterval) {
                        ForEach(AdvertisingIntervalOption.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    Button("書き込む") {
                        viewModel.writeAdvertisingInterval()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }


            Section("Advertising Time") {
                characteristicPickerEditor(
                    currentValue: viewModel.connectedSnapshot.advertisingTimeText,
                    onRead: { viewModel.readCharacteristic(.advertisingTime) }
                ) {
                    Picker("設定値", selection: $viewModel.advertisingTime) {
                        ForEach(AdvertisingTimeOption.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    Button("書き込む") {
                        viewModel.writeAdvertisingTime()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }

            Section("Tx Power") {
                characteristicPickerEditor(
                    currentValue: viewModel.connectedSnapshot.txPowerText,
                    onRead: { viewModel.readCharacteristic(.txPower) }
                ) {
                    Picker("設定値", selection: $viewModel.txPower) {
                        ForEach(TxPowerOption.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    Button("書き込む") {
                        viewModel.writeTxPower()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }

            Section("Pincode") {
                characteristicTextEditor(
                    currentValue: pincodeStore.currentPincode,
                    placeholder: "16進数8桁",
                    text: $viewModel.newPincode,
                    keyboard: .default,
                    onRead: {},
                    onWrite: { viewModel.writeConnectedPincode() },
                    showsReadButton: false
                )
            }
            
            ForEach(0..<viewModel.slots.count, id: \.self) { index in
                let slot = viewModel.slots[index]
                Section(slot.title) {
                    Text("UUID")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    characteristicTextEditor(
                        currentValue: currentConnectedSlotValue(slotIndex: slot.slotIndex)?.identity.uuid.hyphenated ?? "-",
                        placeholder: "16進数32桁",
                        text: Binding(
                            get: { viewModel.slots[index].uuidText },
                            set: { viewModel.slots[index].uuidText = $0 }
                        ),
                        keyboard: .default,
                        onRead: { viewModel.readCharacteristic(slotUUIDField(for: slot.slotIndex)) },
                        onWrite: { viewModel.writeSlotUUID(slotIndex: slot.slotIndex) }
                    )

                    Text("Major")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    characteristicTextEditor(
                        currentValue: currentConnectedSlotValue(slotIndex: slot.slotIndex).map { String($0.identity.major.decimalValue) } ?? "-",
                        placeholder: "0〜16383 の10進数",
                        text: Binding(
                            get: { viewModel.slots[index].majorDecimalText },
                            set: { viewModel.slots[index].majorDecimalText = $0 }
                        ),
                        keyboard: .numberPad,
                        onRead: { viewModel.readCharacteristic(slotMajorField(for: slot.slotIndex)) },
                        onWrite: { viewModel.writeSlotMajor(slotIndex: slot.slotIndex) }
                    )

                    Text("Minor")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    characteristicTextEditor(
                        currentValue: currentConnectedSlotValue(slotIndex: slot.slotIndex).map { String($0.identity.minor.decimalValue) } ?? "-",
                        placeholder: "0〜65535 の10進数",
                        text: Binding(
                            get: { viewModel.slots[index].minorDecimalText },
                            set: { viewModel.slots[index].minorDecimalText = $0 }
                        ),
                        keyboard: .numberPad,
                        onRead: { viewModel.readCharacteristic(slotMinorField(for: slot.slotIndex)) },
                        onWrite: { viewModel.writeSlotMinor(slotIndex: slot.slotIndex) }
                    )
                }
            }
        }
    }

    private var registerSection: some View {
        Section("変更内容の確定") {
            Text("registerコマンドで書き込んだ内容を確定させるまでビーコンに値が反映されません")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Button(viewModel.hasPendingWrites ? "書き込み内容を確定する" : "確定待ちの変更はありません") {
                showRegisterAlert = true
            }
            .disabled(!viewModel.hasPendingWrites)
            .buttonStyle(.borderedProminent)
        }
    }

    private func characteristicTextEditor(
        currentValue: String,
        placeholder: String,
        text: Binding<String>,
        keyboard: UIKeyboardType,
        onRead: @escaping () -> Void,
        onWrite: @escaping () -> Void,
        showsReadButton: Bool = true
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            currentValuePanel(currentValue)

            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            HStack(spacing: 12) {
                if showsReadButton {
                    Button("読み込む") {
                        onRead()
                    }
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity)
                }

                Button("書き込む") {
                    onWrite()
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 4)
    }

    private func characteristicPickerEditor<Content: View>(
        currentValue: String,
        onRead: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            currentValuePanel(currentValue)

            content()

            Button("読み込む") {
                onRead()
            }
            .buttonStyle(.bordered)
        }
        .padding(.vertical, 4)
    }

    private func currentValuePanel(_ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("現在値")
                .font(.caption)
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                Text(value.isEmpty ? "-" : value)
                    .font(.callout.monospaced())
                    .foregroundStyle(.primary)
                    .textSelection(.enabled)
                    .lineLimit(1)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
            }
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color(.separator), lineWidth: 0.8)
            }
        }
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

    private func currentConnectedSlotValue(slotIndex: Int) -> BeaconSlotConfiguration? {
        guard viewModel.connectedSnapshot.slots.indices.contains(slotIndex) else { return nil }
        return viewModel.connectedSnapshot.slots[slotIndex]
    }

    private func keyValueRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value.isEmpty ? "-" : value)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
                .lineLimit(1)
                .truncationMode(.middle)
        }
    }

    private func connectionStateText(_ state: BluetoothState) -> String {
        switch state {
        case .idle: return "Idle"
        case .scanning: return "Scanning"
        case .connecting: return "Connecting"
        case .connected: return "Connected"
        }
    }
}
