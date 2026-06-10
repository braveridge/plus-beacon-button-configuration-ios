import Foundation
import Combine

@MainActor
final class CurrentPincodeStore: ObservableObject {
    static let shared = CurrentPincodeStore()

    private let storageKey = "oss.shared.pincode"

    @Published var currentPincode: String

    private init() {
        let stored = UserDefaults.standard.string(forKey: storageKey)
        currentPincode = Self.normalize(stored) ?? "83C2CE4F"
    }

    func update(_ value: String) {
        let normalized = Self.normalize(value) ?? "83C2CE4F"
        currentPincode = normalized
        UserDefaults.standard.set(normalized, forKey: storageKey)
    }

    private static func normalize(_ value: String?) -> String? {
        guard let value else { return nil }
        let normalized = value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        return normalized.isEmpty ? nil : normalized
    }
}
