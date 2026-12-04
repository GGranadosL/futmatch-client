import Foundation

// MARK: - Fetch

public protocol FetchMatchTemplatesUseCaseProtocol {
    /// The authenticated admin's saved templates, most recently updated first.
    func execute() async throws -> [MatchTemplate]
}

struct FetchMatchTemplatesUseCase: FetchMatchTemplatesUseCaseProtocol {
    private let repository: AdminMatchRepositoryProtocol

    init(repository: AdminMatchRepositoryProtocol) {
        self.repository = repository
    }

    func execute() async throws -> [MatchTemplate] {
        try await repository.fetchMatchTemplates()
    }
}

// MARK: - Delete

public protocol DeleteMatchTemplateUseCaseProtocol {
    /// Deletes a saved template. Published matches are never affected.
    /// Returns `false` when the server had no such template for this admin,
    /// which the caller can treat as already removed.
    @discardableResult
    func execute(templateId: String) async throws -> Bool
}

struct DeleteMatchTemplateUseCase: DeleteMatchTemplateUseCaseProtocol {
    private let repository: AdminMatchRepositoryProtocol

    init(repository: AdminMatchRepositoryProtocol) {
        self.repository = repository
    }

    @discardableResult
    func execute(templateId: String) async throws -> Bool {
        try await repository.deleteMatchTemplate(templateId: templateId)
    }
}
