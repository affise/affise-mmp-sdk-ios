import Foundation

internal final class ProviderValueChangeInternalEvent: InternalEvent {
    init(providers: [ProviderType: Any?]) {
        super.init()

        for (type, value) in providers {
            addPropertyRaw(type.provider, value)
        }
    }

    override func getName() -> InternalEventName {
        return .PROVIDER_VALUE_CHANGE
    }
}
