import Foundation

@MainActor
final class StartRangingRegisteredBeaconsUseCase {
    private let repository: BeaconRepository
    private let registrationStore: RegisteredBeaconStore

    init(repository: BeaconRepository, registrationStore: RegisteredBeaconStore) {
        self.repository = repository
        self.registrationStore = registrationStore
    }

    func execute() {
        repository.startRegisteredScan(registrations: registrationStore.items)
    }
}
