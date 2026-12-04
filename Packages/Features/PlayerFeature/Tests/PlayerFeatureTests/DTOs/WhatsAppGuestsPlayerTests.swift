import XCTest
@testable import PlayerFeature

final class WhatsAppGuestsPlayerTests: XCTestCase {

    private func listJSON(teamA: String, teamB: String) -> Data {
        Data("""
        {
          "id": "m1", "fieldName": "Cancha", "startTime": 0, "endTime": 3600000,
          "originalPriceInCents": 15000, "totalDiscountInCents": 0, "priceInCents": 15000,
          "genderType": "MIXED", "status": "SCHEDULED", "maxPlayers": 10,
          "teams": { "teamA": \(teamA), "teamB": \(teamB) }
        }
        """.utf8)
    }

    private func detailJSON(extra: String) -> Data {
        Data("""
        {
          "id": "m1", "fieldName": "Cancha", "startTime": 0, "endTime": 3600000,
          "originalPriceInCents": 15000, "totalDiscountInCents": 0, "priceInCents": 15000,
          "genderType": "MIXED", "status": "COMPLETED", "availableSpots": 8, "maxPlayers": 10,
          "teams": {
            "teamA": { "playerCount": 2, "players": [] },
            "teamB": { "playerCount": 0, "players": [] }
          }\(extra)
        }
        """.utf8)
    }

    // MARK: - Decoding

    func test_list_missingGuestCount_decodesAsZero() throws {
        let item = try JSONDecoder().decode(
            MatchListItemV2DTO.self,
            from: listJSON(teamA: #"{"playerCount": 0, "players": []}"#, teamB: #"{"playerCount": 0, "players": []}"#)
        ).toMatchItem()

        XCTAssertEqual(item.teamAWhatsappGuestCount, 0)
        XCTAssertEqual(item.teamBWhatsappGuestCount, 0)
    }

    func test_list_guestsOnlyMatch_showsAvatarsAndCountsSpots() throws {
        let item = try JSONDecoder().decode(
            MatchListItemV2DTO.self,
            from: listJSON(
                teamA: #"{"playerCount": 2, "players": [], "whatsappGuestCount": 2}"#,
                teamB: #"{"playerCount": 0, "players": [], "whatsappGuestCount": 0}"#
            )
        ).toMatchItem()

        XCTAssertEqual(item.teamACardAvatarURLs.count, 2, "Guests-only teams still show avatars")
        XCTAssertTrue(item.teamACardAvatarURLs.allSatisfy { $0 == nil })
        XCTAssertEqual(item.teamAPlayerCount, 2, "playerCount already includes guests")
        XCTAssertEqual(item.spotsLeft, 8)
        XCTAssertTrue(item.teamBCardAvatarURLs.isEmpty)
    }

    func test_detail_derivesGuestCountFromNames_whenCountIsMissing() throws {
        let extra = ##", "whatsappGuests": [{"id": "g1", "name": "Usuario de WhatsApp", "team": "A"}, {"id": "g2", "name": "Pepe", "team": "a"}]"##
        let item = try JSONDecoder().decode(MatchDetailItemDTO.self, from: detailJSON(extra: extra)).toMatchItem()

        XCTAssertEqual(item.teamAWhatsappGuestCount, 2)
        XCTAssertEqual(item.whatsappGuests.map(\.id), ["g1", "g2"])
        XCTAssertEqual(item.whatsappGuests.last?.team, "A")
    }

    func test_detail_withoutGuests_hasNone() throws {
        let item = try JSONDecoder().decode(MatchDetailItemDTO.self, from: detailJSON(extra: "")).toMatchItem()

        XCTAssertTrue(item.whatsappGuests.isEmpty)
        XCTAssertEqual(item.teamAWhatsappGuestCount, 0)
    }

    // MARK: - Card avatars

    func test_cardAvatars_appPlayersFirst_thenGuests_cappedAtThree() {
        let players = [
            MatchPlayer(id: "1", name: "Ana", avatarUrl: "a.png"),
            MatchPlayer(id: "2", name: "Beto", avatarUrl: "b.png")
        ]

        let urls = MatchCardAvatars.urls(players: players, guestCount: 5)

        XCTAssertEqual(urls, ["a.png", "b.png", nil])
    }

    func test_cardAvatars_zeroGuests_addsNoPlaceholders() {
        let urls = MatchCardAvatars.urls(players: [MatchPlayer(id: "1", name: "Ana", avatarUrl: "a.png")], guestCount: 0)

        XCTAssertEqual(urls, ["a.png"])
    }

    // MARK: - Names

    func test_displayName_shortLabelForSavedDefaultsInBothLanguages() {
        XCTAssertEqual(MatchWhatsAppGuest(id: "1", name: "WhatsApp user", team: "A").displayName(shortDefault: "Guest"), "Guest")
        XCTAssertEqual(MatchWhatsAppGuest(id: "2", name: "Usuario de WhatsApp", team: "B").displayName(shortDefault: "Guest"), "Guest")
        XCTAssertEqual(MatchWhatsAppGuest(id: "3", name: "El Chino", team: "B").displayName(shortDefault: "Guest"), "El Chino")
    }

    func test_parse_dropsMalformedEntries() {
        let guests = MatchWhatsAppGuest.parse([
            ["id": "g1", "name": "Pepe", "team": "B"],
            ["id": "g2", "team": "X"],
            ["name": "Sin id", "team": "A"]
        ])

        XCTAssertEqual(guests, [MatchWhatsAppGuest(id: "g1", name: "Pepe", team: "B")])
    }
}
