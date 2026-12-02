import Foundation

// MARK: - Add WhatsApp guest

protocol AddWhatsAppGuestUseCaseProtocol {
    /// Reserves a real spot on `team` (`"A"`/`"B"`) for a guest without an
    /// account. A blank `name` is sent as the localized default name.
    func execute(matchId: String, name: String, team: String) async throws
}

enum AddWhatsAppGuestValidationError: Error, Equatable {
    case nameTooLong
    case invalidTeam
}

struct AddWhatsAppGuestUseCase: AddWhatsAppGuestUseCaseProtocol {
    private let repository: AdminMatchRepositoryProtocol
    /// Localized "WhatsApp user" / "Usuario de WhatsApp", stored as the guest's
    /// name when the admin leaves the field blank.
    private let defaultName: String

    init(repository: AdminMatchRepositoryProtocol, defaultName: String) {
        self.repository = repository
        self.defaultName = defaultName
    }

    func execute(matchId: String, name: String, team: String) async throws {
        guard team == "A" || team == "B" else { throw AddWhatsAppGuestValidationError.invalidTeam }
        let resolved = Self.resolvedName(name, defaultName: defaultName)
        guard resolved.count <= WhatsAppGuest.maxNameLength else {
            throw AddWhatsAppGuestValidationError.nameTooLong
        }
        try await repository.addWhatsAppGuest(matchId: matchId, name: resolved, team: team)
    }

    /// Trims outer whitespace and control characters (the backend rejects
    /// control characters); falls back to `defaultName` when nothing is left.
    static func resolvedName(_ raw: String, defaultName: String) -> String {
        let cleaned = String(String.UnicodeScalarView(
            raw.unicodeScalars.filter { !CharacterSet.controlCharacters.contains($0) }
        ))
        let trimmed = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? defaultName : trimmed
    }
}

// MARK: - Remove WhatsApp guest

protocol RemoveWhatsAppGuestUseCaseProtocol {
    func execute(matchId: String, guestId: String) async throws
}

struct RemoveWhatsAppGuestUseCase: RemoveWhatsAppGuestUseCaseProtocol {
    private let repository: AdminMatchRepositoryProtocol

    init(repository: AdminMatchRepositoryProtocol) {
        self.repository = repository
    }

    func execute(matchId: String, guestId: String) async throws {
        try await repository.removeWhatsAppGuest(matchId: matchId, guestId: guestId)
    }
}
