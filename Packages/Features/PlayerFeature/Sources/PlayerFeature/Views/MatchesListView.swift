import SwiftUI
import CoreLocation
import FMDesignSystem

// MARK: - Player Status

enum PlayerStatus: String {
    case joined = "JOINED"
    case reserved = "RESERVED"
}

// MARK: - Match Status

/// Match lifecycle state as returned by the backend.
enum MatchStatus: String, Equatable {
    case scheduled     = "SCHEDULED"
    case inProgress    = "IN_PROGRESS"
    case pendingResult = "PENDING_RESULT"
    case completed     = "COMPLETED"
    case canceled      = "CANCELED"

    /// The backend emits both spellings for cancellation ("CANCELED"/"CANCELLED"),
    /// so raw-value decoding alone would misfile those matches under `.scheduled`.
    init(backend value: String) {
        switch value.uppercased() {
        case "IN_PROGRESS":    self = .inProgress
        case "PENDING_RESULT": self = .pendingResult
        case "COMPLETED":      self = .completed
        case "CANCELED",
             "CANCELLED":      self = .canceled
        default:               self = .scheduled
        }
    }

    var displayName: String {
        switch self {
        case .scheduled:     return L10n.MatchStatus.scheduled
        case .inProgress:    return L10n.MatchStatus.inProgress
        case .pendingResult: return L10n.MatchStatus.pendingResult
        case .completed:     return L10n.MatchStatus.completed
        case .canceled:      return L10n.MatchStatus.canceled
        }
    }
}

// MARK: - Match Data Models

struct MatchPlayer: Identifiable, Hashable {
    let id: String
    let playerId: String
    let name: String
    let avatarUrl: String?
    let avatarImage: Image?
    let status: PlayerStatus
    let country: String?

    init(
        id: String = UUID().uuidString,
        playerId: String = "",
        name: String,
        avatarUrl: String? = nil,
        avatarImage: Image? = nil,
        status: PlayerStatus = .joined,
        country: String? = nil
    ) {
        self.id = id
        self.playerId = playerId
        self.name = name
        self.avatarUrl = avatarUrl
        self.avatarImage = avatarImage
        self.status = status
        self.country = country
    }

    /// Flag emoji derived from ISO-2 country code (e.g. "MX" → "🇲🇽"). Nil when unknown.
    var countryFlag: String? {
        guard let iso = country?.uppercased(),
              iso.count == 2,
              iso.unicodeScalars.allSatisfy({ $0.value >= 65 && $0.value <= 90 })
        else { return nil }
        return iso.unicodeScalars.map { String(Unicode.Scalar($0.value + 127397)!) }.joined()
    }

    static func == (lhs: MatchPlayer, rhs: MatchPlayer) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - Match Goals Summary

struct MatchPlayerGoal: Identifiable, Hashable {
    let id: String
    let name: String
    let goals: Int
}

struct MatchTeamGoalBreakdown: Hashable {
    let playerGoals: [MatchPlayerGoal]
    let externalGoals: Int
}

struct MatchGoalBreakdown: Hashable {
    let teamA: MatchTeamGoalBreakdown
    let teamB: MatchTeamGoalBreakdown
}

struct MatchBestPlayer: Hashable {
    let userId: String
    let name: String
}

/// The person running the match, shown in the detail hero. Never sent to guests.
struct MatchOrganizer: Hashable {
    let userId: String
    let fullName: String
    let avatarUrl: String?
}

/// Name + jersey color snapshot of one team, as stored on the match by the backend.
struct MatchTeamVisual: Hashable {
    let name: String
    let colorHex: String?
}

struct MatchTeamVisuals: Hashable {
    let teamA: MatchTeamVisual
    let teamB: MatchTeamVisual
}

struct MatchItem: Identifiable, Hashable {
    let id: String
    let venueName: String
    let location: String
    let timeRange: String
    let date: String
    let startDate: Date
    /// Kickoff + duration. `nil` when the source doesn't carry it (Core Data cache).
    let endDate: Date?
    let price: String
    let matchType: String
    let spotsLeft: Int
    let teamAPlayers: [MatchPlayer]
    let teamBPlayers: [MatchPlayer]
    let teamAMax: Int
    let teamBMax: Int
    let distance: String
    let duration: String
    let fieldImageUrl: String?
    let fieldImageName: String?
    let shoeType: String
    let fieldType: String
    let hasParking: Bool
    let extraInfo: String?
    let rules: [String]
    let matchStatus: MatchStatus
    let teamAScore: Int?
    let teamBScore: Int?
    let winnerTeam: String?
    let latitude: Double?
    let longitude: Double?
    let goalBreakdown: MatchGoalBreakdown?
    let bestPlayer: MatchBestPlayer?
    /// `nil` for matches created before team identities existed.
    let teamVisuals: MatchTeamVisuals?
    /// Occupied slots per team as reported by the backend. Guest responses carry
    /// these counts with an empty roster (player data is never sent to guests).
    /// `nil` when the source has no separate count — use the roster size.
    let teamAOccupiedCount: Int?
    let teamBOccupiedCount: Int?
    /// `nil` for guests, list/Home sources, and backends that don't send it yet.
    let organizer: MatchOrganizer?
    /// WhatsApp guests per team, already included in `team*OccupiedCount`.
    /// Drives the default avatars on cards. 0 on older backends and public routes.
    let teamAWhatsappGuestCount: Int
    let teamBWhatsappGuestCount: Int
    /// Named WhatsApp guests from the authenticated detail (finished matches use
    /// this snapshot; active ones get names from Firestore). Empty elsewhere.
    let whatsappGuests: [MatchWhatsAppGuest]
    /// Hours before kick-off at which held payments are charged (detail only).
    /// `nil` elsewhere — use `PaymentCaptureWindow`'s fallback.
    let captureWindowHours: Int?

    init(
        id: String = UUID().uuidString,
        venueName: String,
        location: String = "",
        timeRange: String,
        date: String = "",
        startDate: Date = Date(),
        endDate: Date? = nil,
        price: String,
        matchType: String,
        spotsLeft: Int,
        teamAPlayers: [MatchPlayer] = [],
        teamBPlayers: [MatchPlayer] = [],
        teamAMax: Int = 5,
        teamBMax: Int = 5,
        distance: String = "",
        duration: String = "60 min",
        fieldImageUrl: String? = nil,
        fieldImageName: String? = nil,
        shoeType: String = "",
        fieldType: String = "",
        hasParking: Bool = false,
        extraInfo: String? = nil,
        rules: [String] = [],
        matchStatus: MatchStatus = .scheduled,
        teamAScore: Int? = nil,
        teamBScore: Int? = nil,
        winnerTeam: String? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        goalBreakdown: MatchGoalBreakdown? = nil,
        bestPlayer: MatchBestPlayer? = nil,
        teamVisuals: MatchTeamVisuals? = nil,
        teamAOccupiedCount: Int? = nil,
        teamBOccupiedCount: Int? = nil,
        organizer: MatchOrganizer? = nil,
        teamAWhatsappGuestCount: Int = 0,
        teamBWhatsappGuestCount: Int = 0,
        whatsappGuests: [MatchWhatsAppGuest] = [],
        captureWindowHours: Int? = nil
    ) {
        self.id = id
        self.venueName = venueName
        self.location = location
        self.timeRange = timeRange
        self.date = date
        self.startDate = startDate
        self.endDate = endDate
        self.price = price
        self.matchType = matchType
        self.spotsLeft = spotsLeft
        self.teamAPlayers = teamAPlayers
        self.teamBPlayers = teamBPlayers
        self.teamAMax = teamAMax
        self.teamBMax = teamBMax
        self.distance = distance
        self.duration = duration
        self.fieldImageUrl = fieldImageUrl
        self.fieldImageName = fieldImageName
        self.shoeType = shoeType
        self.fieldType = fieldType
        self.hasParking = hasParking
        self.extraInfo = extraInfo
        self.rules = rules
        self.matchStatus = matchStatus
        self.teamAScore = teamAScore
        self.teamBScore = teamBScore
        self.winnerTeam = winnerTeam
        self.latitude = latitude
        self.longitude = longitude
        self.goalBreakdown = goalBreakdown
        self.bestPlayer = bestPlayer
        self.teamVisuals = teamVisuals
        self.teamAOccupiedCount = teamAOccupiedCount
        self.teamBOccupiedCount = teamBOccupiedCount
        self.organizer = organizer
        self.teamAWhatsappGuestCount = teamAWhatsappGuestCount
        self.teamBWhatsappGuestCount = teamBWhatsappGuestCount
        self.whatsappGuests = whatsappGuests
        self.captureWindowHours = captureWindowHours
    }

    /// Avatars for a team on match cards: app players first, then default
    /// avatars for WhatsApp guests, up to three.
    var teamACardAvatarURLs: [String?] {
        MatchCardAvatars.urls(players: teamAPlayers, guestCount: teamAWhatsappGuestCount)
    }
    var teamBCardAvatarURLs: [String?] {
        MatchCardAvatars.urls(players: teamBPlayers, guestCount: teamBWhatsappGuestCount)
    }

    /// Players in each team: the backend count when present, else the roster size.
    var teamAPlayerCount: Int { max(teamAOccupiedCount ?? 0, teamAPlayers.count) }
    var teamBPlayerCount: Int { max(teamBOccupiedCount ?? 0, teamBPlayers.count) }

    /// Snapshot name when available, otherwise the localized "Team A" fallback.
    var teamAName: String { teamVisuals?.teamA.name.nonEmpty ?? L10n.Matches.teamA }
    var teamBName: String { teamVisuals?.teamB.name.nonEmpty ?? L10n.Matches.teamB }
    var teamAColorHex: String? { teamVisuals?.teamA.colorHex }
    var teamBColorHex: String? { teamVisuals?.teamB.colorHex }

    static func == (lhs: MatchItem, rhs: MatchItem) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    /// Map coordinate for the venue, present only when the backend supplied a
    /// valid (non-zero) lat/long pair. Used to open the location in Maps.
    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude, !(latitude == 0 && longitude == 0) else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    /// Backend called the match off.
    var isCanceled: Bool {
        matchStatus == .canceled
    }

    /// Match already took place.
    var isCompleted: Bool {
        matchStatus == .completed
    }

    /// Still going to happen — neither finished nor called off. Single source
    /// of truth for "upcoming": the Reserved tab's Próximos filter and the
    /// Home next-match card must agree, or Home surfaces a match the Reserved
    /// tab deliberately hides. Includes SCHEDULED, IN_PROGRESS, and PENDING_RESULT.
    var isUpcoming: Bool {
        matchStatus != .completed && matchStatus != .canceled
    }

    /// Pill on match cards and the detail info bar: spots left while the match
    /// can still be joined, otherwise what's happening with it.
    func availabilityBadge(spotsLeft: Int, at now: Date = Date()) -> (icon: String, label: String) {
        if isAwaitingResult(at: now) {
            return ("info.circle.fill", L10n.MatchStatus.pendingResult)
        }
        if isOngoing(at: now) {
            return ("sportscourt.fill", L10n.NextGame.inProgress)
        }
        return ("person.2.fill", L10n.Matches.spotsLeft(spotsLeft))
    }

    /// Played, result not in yet. Either the backend already says PENDING_RESULT,
    /// or the end time has passed and its 15-minute status sync hasn't caught up.
    func isAwaitingResult(at now: Date = Date()) -> Bool {
        switch matchStatus {
        case .pendingResult:
            return true
        case .scheduled, .inProgress:
            guard let endDate else { return false }
            return now >= endDate
        case .completed, .canceled:
            return false
        }
    }

    /// Being played right now. The backend moves a match to IN_PROGRESS in a job
    /// that runs every 15 minutes, so a match past kickoff can still arrive as
    /// SCHEDULED — the start/end window covers that gap. Once the end time has
    /// passed it is no longer ongoing, even if the status hasn't caught up.
    func isOngoing(at now: Date = Date()) -> Bool {
        if let endDate, now >= endDate { return false }
        switch matchStatus {
        case .inProgress:
            return true
        case .scheduled:
            guard endDate != nil else { return false }
            return startDate <= now
        default:
            return false
        }
    }

    /// First segment of the full address (e.g. "San Ángel, Ciudad de México" →
    /// "San Ángel") — short enough to fit on a card's pin row.
    var shortLocation: String {
        let trimmed = location.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let first = trimmed.split(separator: ",").first else { return trimmed }
        return first.trimmingCharacters(in: .whitespaces)
    }

    /// Location text for the pin row, falling back to a localized "no
    /// location" label when the backend didn't provide an address.
    var pinLocationText: String {
        shortLocation.isEmpty ? L10n.Matches.noLocation : shortLocation
    }

    /// Straight-line distance in kilometers from `userCoordinate` to this
    /// match's venue. Nil when either coordinate is unavailable.
    func distanceKm(from userCoordinate: CLLocationCoordinate2D?) -> Double? {
        guard let userCoordinate, let coordinate else { return nil }
        let user = CLLocation(latitude: userCoordinate.latitude, longitude: userCoordinate.longitude)
        let venue = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        return user.distance(from: venue) / 1000
    }

    /// Distance in km from `userCoordinate`, formatted with the device
    /// locale's decimal separator (e.g. "6,7 km"). Empty when unavailable.
    func formattedDistance(from userCoordinate: CLLocationCoordinate2D?) -> String {
        guard let km = distanceKm(from: userCoordinate) else { return "" }
        return MatchFormatters.distanceString(km)
    }

    /// Combined "San Ángel · 3.8 km" text for single-line pin rows, falling
    /// back to just the short location or just the distance when one side is missing.
    func pinRowText(userCoordinate: CLLocationCoordinate2D?) -> String {
        let distanceText = formattedDistance(from: userCoordinate)
        return distanceText.isEmpty ? pinLocationText : "\(pinLocationText) · \(distanceText)"
    }
}

struct MatchSection: Identifiable {
    let id: Date
    let title: String
    let matches: [MatchItem]
}

// MARK: - Matches List View

/// Matches tab showing upcoming games grouped by date sections
struct MatchesListView: View {
    @EnvironmentObject private var matchesViewModel: MatchesViewModel
    
    /// Navigation path binding shared from container (custom tab) or local (native tab).
    @Binding var navigationPath: NavigationPath
    
    init(navigationPath: Binding<NavigationPath>? = nil) {
        self._navigationPath = navigationPath ?? .constant(NavigationPath())
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Text(L10n.Matches.upcoming)
                .font(FMTypography.headlineMedium)
                .foregroundColor(FMColors.onBackground)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 8)
            matchesContent
        }
        .background(FMColors.background)
        .fmToast(
            matchesViewModel.refreshErrorMessage ?? L10n.ErrorOverlay.refreshMessage,
            isPresented: $matchesViewModel.refreshFailed,
            style: .error
        )
        .task { await matchesViewModel.loadMatches() }
    }

    // MARK: - Content by State

    @ViewBuilder
    private var matchesContent: some View {
        switch matchesViewModel.state {
        case .idle, .loading:
            skeletonView
        case .loaded(let sections):
            if sections.isEmpty {
                matchesEmptyState
            } else {
                sectionsList(sections)
            }
        case .failed(let message):
            errorView(message: message)
        }
    }
    
    private var matchesEmptyState: some View {
        ScrollView {
            VStack(spacing: 16) {
                Spacer(minLength: 80)
                Image("emptyStateMatches", bundle: .main)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(FMColors.onSurfaceVariant)
                Text(L10n.Matches.noMatchesAvailable)
                    .font(FMTypography.titleLarge)
                    .foregroundColor(FMColors.onBackground)
                    .bold()
                    .multilineTextAlignment(.center)
                Text(L10n.Matches.noMatchesSubtitle)
                    .font(FMTypography.bodySmall)
                    .foregroundColor(FMColors.onSurfaceVariant)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                Spacer(minLength: 80)
            }
            .frame(maxWidth: .infinity)
        }
        .refreshable { await matchesViewModel.reload() }
    }
    
    private var skeletonView: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                // Section header placeholder
                FMSkeleton(cornerRadius: 4)
                    .frame(width: 100, height: 22)
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                    .padding(.bottom, 12)

                // Card placeholders
                VStack(spacing: 12) {
                    ForEach(0..<4, id: \.self) { _ in
                        FMMatchCardSkeleton()
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, FMTabBar.contentBreathingSpace)
        }
        .disabled(true)
    }
    
    private func errorView(message: String) -> some View {
        FMFullScreenError(
            title: matchesViewModel.loadErrorTitle ?? L10n.ErrorOverlay.title,
            message: matchesViewModel.loadErrorMessage ?? L10n.ErrorOverlay.fullScreenMessage,
            retryTitle: L10n.Common.retry,
            onRetry: { Task { await matchesViewModel.reload() } }
        )
    }

    private func sectionsList(_ sections: [MatchSection]) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(Array(sections.enumerated()), id: \.element.id) { index, section in
                    Section {
                        VStack(spacing: 12) {
                            ForEach(section.matches) { match in
                                matchCard(for: match)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 16)
                    } header: {
                        sectionHeader(section.title, showDivider: index > 0)
                    }
                }
            }
            .padding(.bottom, FMTabBar.contentBreathingSpace)
        }
        .refreshable { await matchesViewModel.reload() }
    }

    // MARK: - Section Header
    
    private func sectionHeader(_ title: String, showDivider: Bool) -> some View {
        VStack(spacing: 0) {
            if showDivider {
                Divider()
                    .padding(.horizontal, 16)
            }
            
            Text(title)
                .font(FMTypography.titleLarge)
                .foregroundColor(FMColors.onBackground)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 4)
        }
    }
    
    // MARK: - Match Card
    
    private func matchCard(for match: MatchItem) -> some View {
        let badge = match.availabilityBadge(spotsLeft: match.spotsLeft)
        return FMMatchCard(
            venueName: match.venueName,
            timeRange: match.timeRange,
            price: match.price,
            matchType: match.matchType,
            spotsLeft: match.spotsLeft,
            spotsLabel: badge.label,
            badgeIcon: badge.icon,
            teamA: FMMatchTeam(
                name: match.teamAName,
                avatarURLs: match.teamACardAvatarURLs,
                playerCount: match.teamAPlayerCount,
                colorHex: match.teamAColorHex
            ),
            teamB: FMMatchTeam(
                name: match.teamBName,
                avatarURLs: match.teamBCardAvatarURLs,
                playerCount: match.teamBPlayerCount,
                colorHex: match.teamBColorHex
            ),
            distance: match.formattedDistance(from: matchesViewModel.userCoordinate),
            fieldImageUrl: match.fieldImageUrl,
            location: match.pinLocationText,
            onTap: {
                navigationPath.append(match)
            }
        )
    }
    
}

extension String {
    var nonEmpty: String? { trimmingCharacters(in: .whitespaces).isEmpty ? nil : self }
}
