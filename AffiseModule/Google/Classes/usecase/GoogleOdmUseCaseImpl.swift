import Foundation
import AffiseAttributionLib
import GoogleAdsOnDeviceConversion


class GoogleOdmUseCaseImpl: GoogleOdmUseCase {

    private let firstAppOpenUseCase: FirstAppOpenUseCase
    private let internalEventManager: InternalEventManager?
    private let lockQueue = DispatchQueue(label: "com.affise.google.odm", attributes: .concurrent)
    private var odmInfo: String?
    private var lastNonEmptyOdmInfo: String?

    init(
        firstAppOpenUseCase: FirstAppOpenUseCase,
        internalEventManager: InternalEventManager?
    ) {
        self.firstAppOpenUseCase = firstAppOpenUseCase
        self.internalEventManager = internalEventManager
    }

    func initialize() {
        guard let firstOpenDate = firstAppOpenUseCase.getFirstOpenDate() else {
            return
        }

        ConversionManager.sharedInstance.setFirstLaunchTime(Date(timeIntervalSince1970: firstOpenDate))
        ConversionManager.sharedInstance.fetchAggregateConversionInfo(for: .installation) { [weak self] aggregateConversionInfo, error in
            guard error == nil else {
                debugPrint("ODM error: \(error?.localizedDescription ?? "Unknown")")
                return
            }
            
            self?.lockQueue.async(flags: .barrier) { [weak self] in
                guard let self = self else { return }
                self.odmInfo = aggregateConversionInfo

                guard let newValue = aggregateConversionInfo, !newValue.isEmpty else { return }
                let previousValue = self.lastNonEmptyOdmInfo
                self.lastNonEmptyOdmInfo = newValue
                if let previousValue = previousValue, newValue != previousValue {
                    self.internalEventManager?.sendValueChange([.ODM_INFO: newValue])
                }
            }
        }
    }

    func getOdmInfo() -> String? {
        lockQueue.sync {
            odmInfo
        }
    }
}
