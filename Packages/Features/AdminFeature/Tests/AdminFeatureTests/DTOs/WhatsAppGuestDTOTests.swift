import XCTest
@testable import AdminFeature

final class WhatsAppGuestDTOTests: XCTestCase {

    private let teams = ##""teams": {"teamA": {"players": []}, "teamB": {"players": []}}"##

    func test_detail_missingGuestFields_decodeWithBackwardCompatibleDefaults() throws {
        let dto = try JSONDecoder().decode(AdminMatchDetailItemDTO.self, from: Data("{\(teams)}".utf8))

        XCTAssertEqual(dto.whatsappGuests.count, 0)
        XCTAssertFalse(dto.canCompleteWithoutMvp)
        XCTAssertEqual(dto.teams.teamA.whatsappGuestCount, 0)
    }

    func test_detail_mapsGuestsAndClosingFlag() throws {
        let json = """
        {
          "whatsappGuests": [
            {"id": "abc", "name": "Usuario de WhatsApp", "team": "A"},
            {"id": "", "name": "Sin id", "team": "A"},
            {"id": "def", "name": "Pepe", "team": "Z"}
          ],
          "canCompleteWithoutMvp": true,
          "teams": {"teamA": {"playerCount": 1, "players": [], "whatsappGuestCount": 1},
                    "teamB": {"playerCount": 0, "players": [], "whatsappGuestCount": 0}}
        }
        """
        let snapshot = try JSONDecoder().decode(AdminMatchDetailItemDTO.self, from: Data(json.utf8)).toDomain()

        XCTAssertEqual(snapshot.whatsappGuests, [WhatsAppGuest(id: "abc", name: "Usuario de WhatsApp", team: "A")])
        XCTAssertTrue(snapshot.canCompleteWithoutMvp)
    }

    func test_completeRequest_encodesNullMvpExplicitly() throws {
        let dto = CompleteMatchRequestDTO(
            goals: [],
            externalGoals: [.init(team: "A", goals: 0), .init(team: "B", goals: 0)],
            bestPlayerId: nil,
            absentPlayerIds: []
        )
        let object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(dto)) as? [String: Any]

        XCTAssertTrue(object?.keys.contains("bestPlayerId") == true)
        XCTAssertTrue(object?["bestPlayerId"] is NSNull)
    }

    func test_firestoreGuests_parseAndDropMalformed() {
        let guests = WhatsAppGuestFirestoreDTO.parse([
            ["id": "g1", "name": "Pepe", "team": "b"],
            ["name": "Sin id", "team": "A"]
        ])

        XCTAssertEqual(guests, [WhatsAppGuest(id: "g1", name: "Pepe", team: "B")])
    }
}
