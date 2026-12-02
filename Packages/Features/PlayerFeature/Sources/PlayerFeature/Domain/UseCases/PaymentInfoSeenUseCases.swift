import Foundation

// MARK: - Has Seen Payment Info

protocol HasSeenPaymentInfoUseCaseProtocol {
    func execute() -> Bool
}

struct HasSeenPaymentInfoUseCase: HasSeenPaymentInfoUseCaseProtocol {
    private let store: PaymentInfoSeenStoring

    init(store: PaymentInfoSeenStoring) {
        self.store = store
    }

    func execute() -> Bool {
        store.hasSeen
    }
}

// MARK: - Mark Payment Info Seen

protocol MarkPaymentInfoSeenUseCaseProtocol {
    func execute()
}

struct MarkPaymentInfoSeenUseCase: MarkPaymentInfoSeenUseCaseProtocol {
    private let store: PaymentInfoSeenStoring

    init(store: PaymentInfoSeenStoring) {
        self.store = store
    }

    func execute() {
        store.markSeen()
    }
}
