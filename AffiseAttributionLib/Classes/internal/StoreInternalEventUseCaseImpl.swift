import Foundation

class StoreInternalEventUseCaseImpl {
    private let repository: InternalEventsRepository

    init(repository: InternalEventsRepository) {
        self.repository = repository
    }
}

extension StoreInternalEventUseCaseImpl: StoreInternalEventUseCase {

    func storeInternalEvent(event: InternalEvent, onSaved: (() -> Void)?) {
        DispatchQueue.global(qos:.background).async { [weak self] in
            guard let self = self else { return }
            self.repository.storeEvent(event: event, urls: CloudConfig.urls)
            onSaved?()
        }
    }
}
