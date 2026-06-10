import Foundation

@MainActor
final class StopRangingRegisteredBeaconsUseCase {
    private let repository: BeaconRepository

    init(repository: BeaconRepository) {
        self.repository = repository
    }

    func execute() {
        repository.stop()
    }
}
