import Foundation

// MARK: - UserDefaults Payment Info Seen Store

/// `UserDefaults`-backed flag: set once the payment-capture explainer has been
/// shown automatically before a payment (opening it from an (i) button does not count).
final class UserDefaultsPaymentInfoSeenStore: PaymentInfoSeenStoring {
    private static let storageKey = "paymentInfo.shownBeforePaying"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var hasSeen: Bool {
        defaults.bool(forKey: Self.storageKey)
    }

    func markSeen() {
        defaults.set(true, forKey: Self.storageKey)
    }
}
