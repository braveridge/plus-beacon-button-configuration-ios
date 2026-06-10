import Foundation
import Combine

@MainActor
final class RegisteredBeaconStore: ObservableObject {
    static let shared = RegisteredBeaconStore()

    private let storageKey = "registered.beacons"
    @Published var items: [RegisteredBeacon] = []

    private init() {
        load()
    }

    func replace(with slots: [BeaconSlotConfiguration]) {
        items = slots.map {
            RegisteredBeacon(
                name: defaultName(for: $0.slotIndex),
                identity: $0.identity
            )
        }
        save()
    }

    func remove(_ item: RegisteredBeacon) {
        items.removeAll { $0.id == item.id }
        save()
    }

    func rename(_ item: RegisteredBeacon, name: String) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var updated = items
        updated[index].name = trimmed
        items = updated
        save()
    }

    private func defaultName(for slotIndex: Int) -> String {
        switch slotIndex {
        case 0: return "ボタン常時発信"
        case 1: return "ボタン小"
        case 2: return "ボタン大"
        default: return "Beacon\(slotIndex)"
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([RegisteredBeacon].self, from: data) else {
            items = []
            return
        }
        items = decoded
    }
}
