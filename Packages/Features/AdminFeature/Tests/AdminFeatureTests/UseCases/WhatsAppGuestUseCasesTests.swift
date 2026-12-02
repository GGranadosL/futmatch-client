import XCTest
import NetworkFramework
@testable import AdminFeature

final class WhatsAppGuestUseCasesTests: XCTestCase {

    private func makeAddSUT(_ repo: MockAdminMatchRepository) -> AddWhatsAppGuestUseCase {
        AddWhatsAppGuestUseCase(repository: repo, defaultName: "Usuario de WhatsApp")
    }

    // MARK: - Add

    func test_add_trimsOuterWhitespace() async throws {
        let repo = MockAdminMatchRepository()

        try await makeAddSUT(repo).execute(matchId: "m-1", name: "  El Chino \n", team: "A")

        XCTAssertEqual(repo.addedGuests.first?.name, "El Chino")
        XCTAssertEqual(repo.addedGuests.first?.team, "A")
        XCTAssertEqual(repo.addedGuests.first?.matchId, "m-1")
    }

    func test_add_blankName_sendsLocalizedDefault() async throws {
        let repo = MockAdminMatchRepository()

        try await makeAddSUT(repo).execute(matchId: "m-1", name: "   ", team: "B")

        XCTAssertEqual(repo.addedGuests.first?.name, "Usuario de WhatsApp")
    }

    func test_add_stripsControlCharacters() async throws {
        let repo = MockAdminMatchRepository()

        try await makeAddSUT(repo).execute(matchId: "m-1", name: "Pe\u{0007}pe", team: "A")

        XCTAssertEqual(repo.addedGuests.first?.name, "Pepe")
    }

    func test_add_nameOver80Characters_isRejectedWithoutCallingBackend() async {
        let repo = MockAdminMatchRepository()

        do {
            try await makeAddSUT(repo).execute(matchId: "m-1", name: String(repeating: "a", count: 81), team: "A")
            XCTFail("Expected nameTooLong")
        } catch {
            XCTAssertEqual(error as? AddWhatsAppGuestValidationError, .nameTooLong)
        }
        XCTAssertTrue(repo.addedGuests.isEmpty)
    }

    func test_add_rejectsUnknownTeam() async {
        let repo = MockAdminMatchRepository()

        do {
            try await makeAddSUT(repo).execute(matchId: "m-1", name: "Pepe", team: "C")
            XCTFail("Expected invalidTeam")
        } catch {
            XCTAssertEqual(error as? AddWhatsAppGuestValidationError, .invalidTeam)
        }
    }

    // MARK: - Remove

    func test_remove_forwardsGuestId() async throws {
        let repo = MockAdminMatchRepository()

        try await RemoveWhatsAppGuestUseCase(repository: repo).execute(matchId: "m-1", guestId: "g-2")

        XCTAssertEqual(repo.removedGuestIds, ["g-2"])
    }

    // MARK: - Error mapping

    func test_errorMapping_matchFullAndTeamFull_areSlotTaken() {
        for code in ["MATCH_FULL", "MATCH_TEAM_FULL"] {
            let error = APIError.serverError(statusCode: 409, title: "", message: "", errorCode: code)
            XCTAssertEqual(WhatsAppGuestChangeError.from(error), .slotTaken, code)
        }
    }

    func test_errorMapping_otherFailures_areGeneric() {
        XCTAssertEqual(WhatsAppGuestChangeError.from(APIError.notFound), .generic)
        XCTAssertEqual(
            WhatsAppGuestChangeError.from(APIError.serverError(statusCode: 409, title: "", message: "", errorCode: "")),
            .generic
        )
        XCTAssertEqual(WhatsAppGuestChangeError.from(TestError.boom), .generic)
    }

    // MARK: - Display name

    func test_displayName_usesShortLabelForSavedDefaults_only() {
        XCTAssertEqual(WhatsAppGuest(id: "1", name: "Usuario de WhatsApp", team: "A").displayName(shortDefault: "Invitado"), "Invitado")
        XCTAssertEqual(WhatsAppGuest(id: "2", name: "WhatsApp user", team: "A").displayName(shortDefault: "Invitado"), "Invitado")
        XCTAssertEqual(WhatsAppGuest(id: "3", name: "El Chino", team: "A").displayName(shortDefault: "Invitado"), "El Chino")
    }
}
