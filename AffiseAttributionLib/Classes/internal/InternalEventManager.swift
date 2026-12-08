import Foundation

public final class InternalEventManager {
    private let storeInternalEventUseCase: StoreInternalEventUseCase
    private let sendDataToServerUseCase: SendDataToServerUseCase

    internal init(
        storeInternalEventUseCase: StoreInternalEventUseCase,
        sendDataToServerUseCase: SendDataToServerUseCase
    ) {
        self.storeInternalEventUseCase = storeInternalEventUseCase
        self.sendDataToServerUseCase = sendDataToServerUseCase
    }

    public func sendValueChange(_ providers: [ProviderType: Any?]) {
        let event = ProviderValueChangeInternalEvent(providers: providers)
        storeInternalEventUseCase.storeInternalEvent(event: event) { [sendDataToServerUseCase] in
            sendDataToServerUseCase.send(withDelay: false, sendEmpty: false)
        }
    }
}
