import SwiftUI

struct NFCSettingsView: View {
    @StateObject private var pincodeStore = CurrentPincodeStore.shared
    @StateObject private var viewModel = NFCViewModel()

    var body: some View {
        Form {
            commandSection
            commandPinSection
            statusSection
            basicConfigurationSection
            beaconSlotsSection
        }
        .scrollDismissesKeyboard(.immediately)
        .navigationTitle("NFC設定")
        .navigationBarTitleDisplayMode(.inline)
        .alert("実行結果", isPresented: Binding(
            get: { viewModel.message != nil },
            set: { newValue in
                if !newValue { viewModel.message = nil }
            }
        )) {
            Button("OK", role: .cancel) {
                viewModel.message = nil
            }
        } message: {
            Text(viewModel.message ?? "")
        }
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
    }

    private var statusSection: some View {
        Section("読み込んだデバイスの設定情報") {
            keyValueRow("Device ID", value: viewModel.deviceId)
            keyValueRow("FW Version", value: viewModel.firmwareVersion)
            keyValueRow("Init State", value: viewModel.initStateText)
            keyValueRow("BLE Mode", value: viewModel.bleMode.title)
        }
    }

    private var commandSection: some View {
        Section("NFCコマンド") {
            Button("RABコマンド　全設定読み込み") {
                viewModel.readCurrentConfiguration()
            }

            Button("WABコマンド　全設定書き込み") {
                viewModel.writeCurrentConfiguration()
            }

            Button("WSSコマンド　動作中にする") {
                viewModel.startAdvertising()
            }

            Button("WSEコマンド　停止中にする") {
                viewModel.stopAdvertising()
            }
        }
    }
    private var commandPinSection: some View {
        Section(){
            TextField("新しいPincode (16進数8桁)", text: $viewModel.newPincode)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)
            
            Button("WPCコマンド　Pincodeを変更する") {
                viewModel.changePincode()
            }
        }
    }

    private var basicConfigurationSection: some View {
        Section("読み込んだデバイスの設定情報(可変)") {

            Picker("Advertising Interval", selection: $viewModel.advertisingInterval) {
                ForEach(AdvertisingIntervalOption.allCases) { option in
                    Text(option.title).tag(option)
                }
            }

            Picker("Advertising Time", selection: $viewModel.advertisingTime) {
                ForEach(AdvertisingTimeOption.allCases) { option in
                    Text(option.title).tag(option)
                }
            }

            Picker("Tx Power", selection: $viewModel.txPower) {
                ForEach(TxPowerOption.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
        }
    }

    private var beaconSlotsSection: some View {
        Section("読み込んだビーコンの設定情報(可変)") {
            ForEach($viewModel.slots) { $slot in
                VStack(alignment: .leading, spacing: 10) {
                    Text(slot.title)
                        .font(.headline)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("UUID(16進数)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        TextField("32桁の16進数UUID", text: $slot.uuidText)
                            .textFieldStyle(.roundedBorder)
                    }
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Major(10進数)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("10進数", text: $slot.majorDecimalText)
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Minor(10進数)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("10進数", text: $slot.minorDecimalText)
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }

    private func keyValueRow(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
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
}
