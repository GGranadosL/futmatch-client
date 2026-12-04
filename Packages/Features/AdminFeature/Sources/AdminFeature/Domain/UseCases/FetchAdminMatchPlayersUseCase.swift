import Foundation

protocol FetchAdminMatchPlayersUseCaseProtocol {
    func execute(matchId: String) async throws -> AdminMatchDetailSnapshot
}

struct FetchAdminMatchPlayersUseCase: FetchAdminMatchPlayersUseCaseProtocol {
    private let repository: AdminMatchRepositoryProtocol

    init(repository: AdminMatchRepositoryProtocol) {
        self.repository = repository
    }

    func execute(matchId: String) async throws -> AdminMatchDetailSnapshot {
        try await repository.fetchMatchDetail(matchId: matchId)
    }
}
