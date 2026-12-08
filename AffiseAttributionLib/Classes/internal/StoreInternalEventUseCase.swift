/**
 * Event use case for store InternalEvent
 */
protocol StoreInternalEventUseCase {

    /**
     * Store InternalEvent
     */
    func storeInternalEvent(event: InternalEvent, onSaved: (() -> Void)?)
}

extension StoreInternalEventUseCase {
    func storeInternalEvent(event: InternalEvent) {
        storeInternalEvent(event: event, onSaved: nil)
    }
}
