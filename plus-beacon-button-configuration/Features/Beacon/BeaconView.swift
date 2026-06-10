import SwiftUI
import CoreLocation

struct BeaconView: View {
    @StateObject private var viewModel = BeaconViewModel()
    @StateObject private var pincodeStore = CurrentPincodeStore.shared

    var body: some View {
        Form {
            registrationSection
            scanSection
            detectedSection
        }
        .scrollDismissesKeyboard(.immediately)
        .navigationTitle("iBeacon探索")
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
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
    }

    private var registrationSection: some View {
        Section("登録済み Beacon") {
            HStack {
                Text("Pincode")
                Spacer()
                Text(pincodeStore.currentPincode)
                    .foregroundStyle(.secondary)
            }

            Button("NFCから Beacon0〜2 を登録") {
                viewModel.beginRegistrationRead()
            }

            if viewModel.registrations.isEmpty {
                Text("まだ登録済み Beacon はありません。NFCで読み取ると Beacon0〜2 をその場で反映します。")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.registrations) { registration in
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("表示名", text: Binding(
                            get: { viewModel.editingNames[registration.id, default: registration.name] },
                            set: { viewModel.editingNames[registration.id] = $0 }
                        ))
                        .textFieldStyle(.roundedBorder)

                        Text(registration.identity.uuid.hyphenated)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text("major: \(registration.identity.major.decimalValue) / minor: \(registration.identity.minor.decimalValue)")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        HStack {
                            if viewModel.hasPendingNameChange(for: registration) {
                                Button("名前を保存") {
                                    viewModel.rename(registration)
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            Spacer()
                            Button("削除", role: .destructive) {
                                viewModel.remove(registration)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private var scanSection: some View {
        Section("探索") {
            HStack {
                Text("位置情報権限")
                Spacer()
                Text(authorizationText(viewModel.authorizationStatus))
                    .foregroundStyle(.secondary)
            }

            if viewModel.isScanning {
                Button("スキャン停止") {
                    viewModel.stopScan()
                }
            } else {
                Button("登録済みUUIDでスキャン開始") {
                    viewModel.startScan()
                }
                .disabled(viewModel.registrations.isEmpty)
            }
        }
    }

    private var detectedSection: some View {
        Section("検出結果") {
            if viewModel.detectedRows.isEmpty {
                Text("検出結果はまだありません。")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.detectedRows) { row in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack{
                            Text(row.displayName)
                            if row.beacon.longPress {
                                Text("長押し")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.orange)
                            }
                            Spacer()
                            Text("更新: \(row.beacon.lastSeen.formatted(date: .omitted, time: .standard))")
                        }.font(.headline.weight(.semibold))
                        VStack(alignment: .leading,spacing:0){
                            Text(row.identityText)
                            Text(row.beacon.batteryAlarm ? "電池交換推奨" : "電池状態: 良好").foregroundStyle(row.beacon.batteryAlarm ? Color.red : Color.secondary)
                            Text("Proximity: \(row.proximityText)")
                            Text(String(format: "Accuracy: %.2fm", row.beacon.accuracy))
                            Text(String(format: "Loss: %.1f%%", row.beacon.lossRate))
                            Text("RSSI \(row.beacon.rssi)")
                        } .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private func authorizationText(_ status: CLAuthorizationStatus) -> String {
        switch status {
        case .authorizedAlways: return "Always"
        case .authorizedWhenInUse: return "When In Use"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        case .notDetermined: return "Not Determined"
        @unknown default: return "Unknown"
        }
    }
}
