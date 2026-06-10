import SwiftUI

struct HomeView: View {
    private enum Destination: Hashable {
        case nfcSettings
        case beaconDiscovery
        case bluetoothConnection
    }

    @StateObject private var pincodeStore = CurrentPincodeStore.shared
    @State private var selectedDestination: Destination?

    var body: some View {
        List {
            Section("主要機能") {
                Button {
                    selectedDestination = .nfcSettings
                } label: {
                    Label("NFC設定の読取・書込", systemImage: "wave.3.right.circle")
                }

                Button {
                    selectedDestination = .beaconDiscovery
                } label: {
                    Label("iBeacon探索", systemImage: "dot.radiowaves.left.and.right")
                }

                Button {
                    selectedDestination = .bluetoothConnection
                } label: {
                    Label("Bluetooth® LE接続と設定確認", systemImage: "app.connected.to.app.below.fill")
                }
            }
            
            Section("Pincode") {
                TextField("16進数8桁のPincode", text: Binding(
                    get: { pincodeStore.currentPincode },
                    set: { pincodeStore.update($0) }
                ))
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()

                VStack(alignment: .leading,spacing:3){
                    Text("NFC・Bluetooth接続にはPincodeが必要です(初期値:83C2CE4F)")
                    Text("Pincodeの変更はNFC設定のWPCコマンドより行なってください")
                }
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .scrollDismissesKeyboard(.immediately)
        .navigationTitle("＋Beaconボタン OSS")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: destinationBinding(for: .nfcSettings)) {
            NFCSettingsView()
        }
        .navigationDestination(isPresented: destinationBinding(for: .beaconDiscovery)) {
            BeaconView()
        }
        .navigationDestination(isPresented: destinationBinding(for: .bluetoothConnection)) {
            BluetoothView()
        }
    }

    private func destinationBinding(for destination: Destination) -> Binding<Bool> {
        Binding(
            get: { selectedDestination == destination },
            set: { isActive in
                selectedDestination = isActive ? destination : nil
            }
        )
    }
}
