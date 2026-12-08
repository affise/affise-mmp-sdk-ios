import Foundation

class RetrieveReferrerUseCase {

    weak var internalEventManager: InternalEventManager?
    private let referrerLock = NSLock()
    private var referrerURL: URL?
    private var lastNonEmptyReferrer: String?

    
    /**
     * Set referrerURL
     */
    func setReferrer(_ url: URL?) {
        let newValue = url?.absoluteString ?? ""
        referrerLock.lock()
        let previousValue = lastNonEmptyReferrer
        referrerURL = url
        if !newValue.isEmpty {
            lastNonEmptyReferrer = newValue
        }
        referrerLock.unlock()

        if let previousValue = previousValue, !newValue.isEmpty, newValue != previousValue {
            internalEventManager?.sendValueChange([.REFERRER: newValue])
        }
    }
    
    func getReferrer() -> String? {
        referrerLock.lock()
        defer { referrerLock.unlock() }
        return referrerURL?.absoluteString
    }
    
    /**
     * Return referrer URL
     */
    func getReferrerUrl(_ callback: @escaping OnReferrerCallback) {
        callback(getReferrer())
    }
    
    /**
     * Return referrer URL parameter by key
     */
    func getReferrerUrlValue(_ key: ReferrerKey, _ callback: @escaping OnReferrerCallback) {
        callback(getReferrer()?.getQueryStringParameter(key.value()))
    }
} 
