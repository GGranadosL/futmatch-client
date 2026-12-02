import XCTest
import NetworkFramework
@testable import AdminFeature

@MainActor
final class AdminMatchDetailGuestsTests: XCTestCase {

    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func makeSUT(
        match: AdminMatch? = nil,
        isAdmin: Bool = true,
        snapshots: [AdminMatchPlayersSnapshot] = [],
        fetchPlayersUseCase: MockFetchAdminMatchPlayersUseCase = MockFetchAdminMatchPlayersUseCase(),
        addGuestUseCase: MockAddWhatsAppGuestUseCase = MockAddWhatsAppGuestUseCase(),
        removeGuestUseCase: MockRemoveWhatsAppGuestUseCase = MockRemoveWhatsAppGuestUseCase()
    ) -> AdminMatchDetailViewModel {
        let subscribe = MockSubscribeAdminMatchPlayersUseCase()
        subscribe.snapshotsToEmit = snapshots
        let fixedNow = now
        return AdminMatchDetailViewModel(
            match: match ?? .stub(status: .scheduled, startDate: now.addingTimeInterval(3_600), spotsTotal: 4),
            fetchFieldsUseCase: MockFetchAdminFieldsUseCase(),
            subscribeUseCase: subscribe,
            cancelUseCase: MockCancelAdminMatchUseCase(),
            fetchPlayersUseCase: fetchPlayersUseCase,
            rebalanceUseCase: MockRebalanceTeamsUseCase(),
            addGuestUseCase: addGuestUseCase,
            removeGuestUseCase: removeGuestUseCase,
            isAdmin: isAdmin,
            now: { fixedNow }
        )
    }

    private func snapshot(
        a: [AdminMatchPlayer] = [],
        b: [AdminMatchPlayer] = [],
        guests: [WhatsAppGuest]?
    ) -> AdminMatchPlayersSnapshot {
        AdminMatchPlayersSnapshot(teamAPlayers: a, teamBPlayers: b, reservationsByPlayerId: [:], whatsappGuests: guests)
    }

    private let guestA = WhatsAppGuest(id: "g-1", name: "Usuario de WhatsApp", team: "A")
    private let guestA2 = WhatsAppGuest(id: "g-2", name: "Usuario de WhatsApp", team: "A")

    // MARK: - Permissions

    func test_canManageGuests_adminOnScheduledFutureMatch() {
        XCTAssertTrue(makeSUT().canManageGuests)
    }

    func test_canManageGuests_falseForOrganizer() {
        XCTAssertFalse(makeSUT(isAdmin: false).canManageGuests)
    }

    func test_canManageGuests_falseOnceMatchStarted() {
        let started = AdminMatch.stub(status: .scheduled, startDate: now.addingTimeInterval(-60))
        XCTAssertFalse(makeSUT(match: started).canManageGuests)
    }

    func test_canManageGuests_falseWhenNotScheduled() {
        let inProgress = AdminMatch.stub(status: .inProgress, startDate: now.addingTimeInterval(3_600))
        XCTAssertFalse(makeSUT(match: inProgress).canManageGuests)
    }

    // MARK: - Lineup / capacity

    func test_guestsCountTowardsTeamOccupancyAndSpotsLeft() async {
        let sut = makeSUT(snapshots: [snapshot(a: [.stub(id: "p1")], guests: [guestA])])

        await sut.subscribeToPlayers()

        XCTAssertEqual(sut.guests(forTeam: "A"), [guestA])
        XCTAssertEqual(sut.occupiedCount(forTeam: "A"), 2)
        XCTAssertEqual(sut.liveSpotsLeft, 2)
    }

    func test_canAddGuest_falseWhenTeamIsFull() async {
        // spotsTotal 4 → 2 per team; team A holds one player + one guest.
        let sut = makeSUT(snapshots: [snapshot(a: [.stub(id: "p1")], guests: [guestA])])

        await sut.subscribeToPlayers()

        XCTAssertFalse(sut.canAddGuest(toTeam: "A"))
        XCTAssertTrue(sut.canAddGuest(toTeam: "B"))
    }

    func test_documentWithoutGuestsField_keepsPreviousGuests() async {
        let sut = makeSUT(snapshots: [snapshot(guests: [guestA]), snapshot(guests: nil)])

        await sut.subscribeToPlayers()

        XCTAssertEqual(sut.whatsappGuests, [guestA])
    }

    func test_emptyGuestsArray_clearsGuests() async {
        let sut = makeSUT(snapshots: [snapshot(guests: [guestA]), snapshot(guests: [])])

        await sut.subscribeToPlayers()

        XCTAssertTrue(sut.whatsappGuests.isEmpty)
    }

    func test_finalMatch_takesGuestsFromRESTSnapshot() async {
        let fetch = MockFetchAdminMatchPlayersUseCase()
        fetch.result = .success(AdminMatchDetailSnapshot(whatsappGuests: [guestA]))
        let sut = makeSUT(match: .stub(status: .completed), fetchPlayersUseCase: fetch)

        await sut.subscribeToPlayers()

        XCTAssertEqual(sut.whatsappGuests, [guestA])
    }

    // MARK: - Add

    func test_addGuest_success_closesSheetAndReportsSuccess() async {
        let add = MockAddWhatsAppGuestUseCase()
        let sut = makeSUT(snapshots: [snapshot(guests: [])], addGuestUseCase: add)
        await sut.subscribeToPlayers()

        sut.openAddGuest(team: "B")
        sut.updateGuestName("El Chino")
        await sut.addGuest()

        XCTAssertEqual(add.calls.first?.team, "B")
        XCTAssertEqual(add.calls.first?.name, "El Chino")
        XCTAssertNil(sut.guestSheetTeam)
        XCTAssertEqual(sut.guestName, "")
        XCTAssertNotNil(sut.guestChangeSuccess)
        XCTAssertFalse(sut.isGuestActionLoading)
    }

    func test_addGuest_matchFull_keepsSheetOpenWithSlotTakenMessage() async {
        let add = MockAddWhatsAppGuestUseCase()
        add.result = .failure(APIError.serverError(statusCode: 409, title: "", message: "", errorCode: "MATCH_TEAM_FULL"))
        let sut = makeSUT(snapshots: [snapshot(guests: [])], addGuestUseCase: add)
        await sut.subscribeToPlayers()

        sut.openAddGuest(team: "A")
        await sut.addGuest()

        XCTAssertEqual(sut.guestSheetTeam, "A")
        XCTAssertEqual(sut.addGuestError, L10n.AdminMatchDetail.guestSlotTaken)
        XCTAssertNil(sut.guestChangeSuccess)
    }

    func test_addGuest_otherFailure_showsGenericMessage() async {
        let add = MockAddWhatsAppGuestUseCase()
        add.result = .failure(APIError.notFound)
        let sut = makeSUT(snapshots: [snapshot(guests: [])], addGuestUseCase: add)
        await sut.subscribeToPlayers()

        sut.openAddGuest(team: "A")
        await sut.addGuest()

        XCTAssertEqual(sut.addGuestError, L10n.AdminMatchDetail.guestError)
    }

    func test_openAddGuest_ignoredForOrganizer() async {
        let sut = makeSUT(isAdmin: false, snapshots: [snapshot(guests: [])])
        await sut.subscribeToPlayers()

        sut.openAddGuest(team: "A")

        XCTAssertNil(sut.guestSheetTeam)
    }

    func test_updateGuestName_capsAt80Characters() {
        let sut = makeSUT()

        sut.updateGuestName(String(repeating: "x", count: 100))

        XCTAssertEqual(sut.guestName.count, 80)
    }

    // MARK: - Remove

    func test_removeGuest_removesOnlyTheChosenId_amongSameNamedGuests() async {
        let remove = MockRemoveWhatsAppGuestUseCase()
        let sut = makeSUT(snapshots: [snapshot(guests: [guestA, guestA2])], removeGuestUseCase: remove)
        await sut.subscribeToPlayers()

        await sut.removeGuest(guestA2)

        XCTAssertEqual(remove.removedIds, ["g-2"])
        XCTAssertNotNil(sut.guestChangeSuccess)
    }

    func test_removeGuest_failure_setsErrorMessage() async {
        let remove = MockRemoveWhatsAppGuestUseCase()
        remove.result = .failure(TestError.boom)
        let sut = makeSUT(snapshots: [snapshot(guests: [guestA])], removeGuestUseCase: remove)
        await sut.subscribeToPlayers()

        await sut.removeGuest(guestA)

        XCTAssertEqual(sut.removeGuestError, L10n.AdminMatchDetail.guestError)
        XCTAssertFalse(sut.isGuestActionLoading)
    }
}
