import Foundation

@objc
internal enum InternalEventName: Int {
    case SESSION_START
    case PROVIDER_VALUE_CHANGE
    
    var eventName: String {
        switch self {
        case .SESSION_START: return "SessionStart"
        case .PROVIDER_VALUE_CHANGE: return "ProviderValueChange"
        }
    }
}

extension InternalEventName: CaseIterable {
    static func from(_ name: String) -> InternalEventName? {
        return allCases.first { name == $0.eventName }
    }
}
