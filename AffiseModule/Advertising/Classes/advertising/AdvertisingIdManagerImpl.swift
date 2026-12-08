import AdSupport
import AffiseAttributionLib
import AppTrackingTransparency
import Foundation


class AdvertisingIdManagerImpl : AdvertisingIdManager {
    
    private lazy var asIdentifierManager: ASIdentifierManager = ASIdentifierManager.shared() 
    
    private let internalEventManager: InternalEventManager?
    private let advertisingIdLock = NSLock()
    private var advertisingId: String?
    private var lastValidAdvertisingId: String?

    init(internalEventManager: InternalEventManager?) {
        self.internalEventManager = internalEventManager
    }
    
    func initialize() {
        if #available(iOS 14, *) {
            ATTrackingManager.requestTrackingAuthorization { [weak self] status in
                guard let self = self else {
                    return
                }
                if status == .authorized {
                    self.updateAdvertisingId()
                }
            }
        } else if asIdentifierManager.isAdvertisingTrackingEnabled {
            updateAdvertisingId()
        }
    }
    
    private func updateAdvertisingId() {
        let newValue = asIdentifierManager.advertisingIdentifier.uuidString
        let isValid = newValue != "00000000-0000-0000-0000-000000000000"
        advertisingIdLock.lock()
        let previousValue = lastValidAdvertisingId
        advertisingId = newValue
        if isValid {
            lastValidAdvertisingId = newValue
        }
        advertisingIdLock.unlock()

        if let previousValue = previousValue, isValid, newValue != previousValue {
            internalEventManager?.sendValueChange([.ADID: newValue])
        }
    }

    func getAdvertisingId() -> String? {
        advertisingIdLock.lock()
        defer { advertisingIdLock.unlock() }
        return advertisingId
    }

    func isAdvertiserTrackingEnabled() -> Bool {
        if #available(iOS 14, *) {
            return ATTrackingManager.trackingAuthorizationStatus == .authorized
        }

        return asIdentifierManager.isAdvertisingTrackingEnabled
    }

    func isApplicationTrackingEnabled() -> Bool {
        return asIdentifierManager.isAdvertisingTrackingEnabled
    }
}
