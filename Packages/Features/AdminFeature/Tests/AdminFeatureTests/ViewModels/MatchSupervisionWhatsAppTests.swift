import XCTest
@testable import AdminFeature

@MainActor
final class MatchSupervisionWhatsAppTests: XCTestCase {

    private var matchIds: [String] = []

    override func tearDown() {
        matchIds.forEach { MatchGoalsStorage(matchId: $0).clear() }
        matchIds = []
        super.tearDown()
    }

    /// A match that already ended, with a per-test id so UserDefaults drafts don't leak.
    private func makeSUT(
        canCompleteWithoutMvp: Bool,
        players: [AdminMatchPlayer] = [],
        storedMvp: String? = nil,
        complete: MockCompleteMatchUseCase
    ) -> MatchSupervisionViewModel {
        let id = "sup-\(UUID().uuidString)"
        matchIds.append(id)
        var storage = MatchGoalsStorage(matchId: id)
        storage.bestPlayerId = storedMvp
        let subscribe = MockSubscribeAdminMatchPlayersUseCase()
        subscribe.snapshotsToEmit = [
            AdminMatchPlayersSnapshot(teamAPlayers: players, teamBPlayers: [], reservationsByPlayerId: [:])
        ]
        let fetch = MockFetchAdminMatchPlayersUseCase()
        fetch.result = .success(AdminMatchDetailSnapshot(canCompleteWithoutMvp: canCompleteWithoutMvp))
        return MatchSupervisionViewModel(
            match: .stub(id: id, status: .pendingResult, startDate: Date().addingTimeInterval(-10_000)),
            subscribeUseCase: subscribe,
            completeUseCase: complete,
            fetchDetailUseCase: fetch
        )
    }

    func test_guestsOnlyMatch_closesWithoutMvp_andSendsBothExternalGoals() async {
        let complete = MockCompleteMatchUseCase()
        let sut = makeSUT(canCompleteWithoutMvp: true, complete: complete)
        await sut.subscribeToPlayers()
        await sut.loadClosingRules()

        XCTAssertTrue(sut.canFinalize)
        await sut.finalizeMatch()

        let params = try? XCTUnwrap(complete.lastParams)
        XCTAssertNil(params?.bestPlayerId)
        XCTAssertEqual(params?.playerGoals.count, 0)
        XCTAssertEqual(params?.externalGoals.map(\.team), ["A", "B"])
        XCTAssertEqual(params?.externalGoals.map(\.goals), [0, 0])
        XCTAssertEqual(params?.absentPlayerIds, [])
        XCTAssertTrue(sut.completeSucceeded)
    }

    func test_serverAllowsNoMvp_discardsStoredDraftMvp() async {
        let sut = makeSUT(canCompleteWithoutMvp: true, storedMvp: "old-mvp", complete: MockCompleteMatchUseCase())
        XCTAssertEqual(sut.bestPlayerId, "old-mvp")

        await sut.loadClosingRules()

        XCTAssertNil(sut.bestPlayerId)
    }

    func test_mixedMatch_stillRequiresMvp() async {
        let complete = MockCompleteMatchUseCase()
        let sut = makeSUT(canCompleteWithoutMvp: false, players: [.stub(id: "p1")], complete: complete)
        await sut.subscribeToPlayers()
        await sut.loadClosingRules()

        XCTAssertFalse(sut.canFinalize)
        await sut.finalizeMatch()

        XCTAssertNil(complete.lastParams)
        XCTAssertEqual(sut.completeError, L10n.MatchSupervision.bestPlayerRequired)
    }

    func test_mixedMatch_sendsSelectedMvp_andExternalGoalsOnlyAddToScore() async {
        let complete = MockCompleteMatchUseCase()
        let sut = makeSUT(canCompleteWithoutMvp: false, players: [.stub(id: "p1")], complete: complete)
        await sut.subscribeToPlayers()
        await sut.loadClosingRules()

        sut.setBestPlayer("p1")
        sut.addGoal(to: sut.teamAPlayers.first { $0.id == MatchSupervisionViewModel.externalAId }!)
        await sut.finalizeMatch()

        XCTAssertEqual(complete.lastParams?.bestPlayerId, "p1")
        XCTAssertEqual(complete.lastParams?.playerGoals.map(\.userId), ["p1"])
        XCTAssertEqual(complete.lastParams?.externalGoals.first { $0.team == "A" }?.goals, 1)
    }
}
