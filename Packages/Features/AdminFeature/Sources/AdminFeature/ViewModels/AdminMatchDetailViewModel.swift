import Foundation
import NetworkFramework

@MainActor
final class AdminMatchDetailViewModel: ObservableObject {

    let match: AdminMatch

    @Published private(set) var field: AdminFieldItem?
    @Published private(set) var liveTeamAPlayers: [AdminMatchPlayer]?
    @Published private(set) var liveTeamBPlayers: [AdminMatchPlayer]?
    /// WhatsApp guests in the lineup (Firestore while active, REST once final).
    @Published private(set) var whatsappGuests: [WhatsAppGuest] = []
    /// Non-nil when Firestore player stream fails.
    @Published var playersError: String?

    @Published private(set) var isCanceling = false
    @Published private(set) var cancelError: String?
    @Published private(set) var cancelSucceeded = false

    @Published private(set) var isRebalancing = false
    @Published var rebalanceError: String?

    // MARK: WhatsApp guests

    /// Team (`"A"`/`"B"`) whose add-guest sheet is open; `nil` when closed.
    @Published var guestSheetTeam: String?
    @Published var guestName: String = ""
    @Published private(set) var isGuestActionLoading = false
    /// Error shown inside the add-guest sheet (the sheet stays open to retry).
    @Published var addGuestError: String?
    /// Error shown on the detail screen after a failed removal.
    @Published var removeGuestError: String?
    /// Bumped after each confirmed add/remove so the view can show a toast.
    @Published private(set) var guestChangeSuccess: GuestChangeSuccess?

    enum GuestChangeSuccess: Equatable {
        case added(UUID)
        case removed(UUID)
    }

    /// Admin role only — organizers see guests but cannot add/remove them.
    let isAdmin: Bool

    private let fetchFieldsUseCase: FetchAdminFieldsUseCaseProtocol
    private let subscribeUseCase: SubscribeAdminMatchPlayersUseCaseProtocol
    private let cancelUseCase: CancelAdminMatchUseCaseProtocol
    private let fetchPlayersUseCase: FetchAdminMatchPlayersUseCaseProtocol
    private let rebalanceUseCase: RebalanceTeamsUseCaseProtocol
    private let addGuestUseCase: AddWhatsAppGuestUseCaseProtocol
    private let removeGuestUseCase: RemoveWhatsAppGuestUseCaseProtocol
    private let remoteConfig: AdminRemoteConfigProtocol
    private let now: () -> Date

    init(
        match: AdminMatch,
        fetchFieldsUseCase: FetchAdminFieldsUseCaseProtocol,
        subscribeUseCase: SubscribeAdminMatchPlayersUseCaseProtocol,
        cancelUseCase: CancelAdminMatchUseCaseProtocol,
        fetchPlayersUseCase: FetchAdminMatchPlayersUseCaseProtocol,
        rebalanceUseCase: RebalanceTeamsUseCaseProtocol,
        addGuestUseCase: AddWhatsAppGuestUseCaseProtocol,
        removeGuestUseCase: RemoveWhatsAppGuestUseCaseProtocol,
        isAdmin: Bool,
        remoteConfig: AdminRemoteConfigProtocol = AdminRemoteConfig(),
        now: @escaping () -> Date = Date.init
    ) {
        self.match = match
        self.fetchFieldsUseCase = fetchFieldsUseCase
        self.subscribeUseCase = subscribeUseCase
        self.cancelUseCase = cancelUseCase
        self.fetchPlayersUseCase = fetchPlayersUseCase
        self.rebalanceUseCase = rebalanceUseCase
        self.addGuestUseCase = addGuestUseCase
        self.removeGuestUseCase = removeGuestUseCase
        self.isAdmin = isAdmin
        self.remoteConfig = remoteConfig
        self.now = now
    }

    var rules: [String] {
        guard let raw = field?.rules else { return [] }
        return FieldRulesFormatter.parse(raw)
    }

    /// True when the match is within the paid-threshold window — cancellation will trigger refunds.
    var isInPaidWindow: Bool {
        let hoursUntilMatch = match.startDate.timeIntervalSinceNow / 3_600
        return hoursUntilMatch < Double(remoteConfig.cancelMatchPaidThresholdHours)
    }

    func loadField() async {
        do {
            let fields = try await fetchFieldsUseCase.execute()
            field = fields.first { $0.id == match.fieldId }
        } catch {}
    }

    private var isFinalState: Bool {
        match.status == .canceled || match.status == .completed
    }

    func subscribeToPlayers() async {
        if isFinalState {
            do {
                let detail = try await fetchPlayersUseCase.execute(matchId: match.id)
                liveTeamAPlayers = detail.teamA
                liveTeamBPlayers = detail.teamB
                whatsappGuests = detail.whatsappGuests
            } catch {
                guard !error.isCancellation else { return }
                playersError = error.localizedDescription
            }
            return
        }
        do {
            for try await snapshot in subscribeUseCase.execute(matchId: match.id) {
                playersError = nil
                liveTeamAPlayers = snapshot.teamAPlayers
                liveTeamBPlayers = snapshot.teamBPlayers
                // `nil` = document predates guests: keep what is shown.
                if let guests = snapshot.whatsappGuests {
                    whatsappGuests = guests
                }
            }
        } catch {
            guard !error.isCancellation else { return }
            playersError = error.localizedDescription
        }
    }

    func cancelMatch(reason: String) async {
        isCanceling = true
        cancelError = nil
        do {
            try await cancelUseCase.execute(matchId: match.id, reason: reason)
            cancelSucceeded = true
        } catch {
            cancelError = error.localizedDescription
        }
        isCanceling = false
    }

    func clearCancelError() { cancelError = nil }
    func clearRebalanceError() { rebalanceError = nil }

    /// Moves `player` to `targetTeam`, optionally swapping with `swapTarget`.
    /// Performs an optimistic local update and rolls back on API failure.
    func movePlayer(_ player: AdminMatchPlayer, toTeam targetTeam: String, swappingWith swapTarget: AdminMatchPlayer? = nil) async {
        let sourceTeam: String
        if liveTeamAPlayers?.contains(player) == true { sourceTeam = "A" }
        else if liveTeamBPlayers?.contains(player) == true { sourceTeam = "B" }
        else { return }

        guard sourceTeam != targetTeam else { return }

        let previousA = liveTeamAPlayers
        let previousB = liveTeamBPlayers

        // Optimistic update
        var newA = liveTeamAPlayers ?? []
        var newB = liveTeamBPlayers ?? []

        if sourceTeam == "A" {
            newA.removeAll { $0.id == player.id }
            newB.append(player)
        } else {
            newB.removeAll { $0.id == player.id }
            newA.append(player)
        }
        if let swap = swapTarget {
            if targetTeam == "A" {
                newA.removeAll { $0.id == swap.id }
                newB.append(swap)
            } else {
                newB.removeAll { $0.id == swap.id }
                newA.append(swap)
            }
        }
        liveTeamAPlayers = newA
        liveTeamBPlayers = newB

        var assignments: [(userId: String, team: String)] = [(userId: player.playerId, team: targetTeam)]
        if let swap = swapTarget {
            assignments.append((userId: swap.playerId, team: sourceTeam))
        }

        isRebalancing = true
        do {
            try await rebalanceUseCase.execute(matchId: match.id, assignments: assignments)
        } catch {
            liveTeamAPlayers = previousA
            liveTeamBPlayers = previousB
            rebalanceError = L10n.AdminMatchDetail.rebalanceError
        }
        isRebalancing = false
    }

    // MARK: - WhatsApp guests

    func guests(forTeam team: String) -> [WhatsAppGuest] {
        whatsappGuests.filter { $0.team == team }
    }

    /// Per-team capacity; fixed for the match, independent of the live roster.
    var perTeamCapacity: Int { max(1, match.spotsTotal / 2) }

    /// App players + guests currently holding a spot on `team`.
    func occupiedCount(forTeam team: String) -> Int {
        let players = (team == "A" ? liveTeamAPlayers : liveTeamBPlayers)?.count ?? 0
        return players + guests(forTeam: team).count
    }

    /// Spots left across both teams, from the live lineup once it has loaded.
    var liveSpotsLeft: Int {
        guard liveTeamAPlayers != nil, liveTeamBPlayers != nil else { return match.spotsLeft }
        return max(0, match.spotsTotal - occupiedCount(forTeam: "A") - occupiedCount(forTeam: "B"))
    }

    /// Admin-only, scheduled matches that have not started. The server
    /// re-validates status and capacity when saving.
    var canManageGuests: Bool {
        isAdmin && match.status == .scheduled && match.startDate > now()
    }

    /// True when an empty slot on `team` can open the add-guest sheet.
    func canAddGuest(toTeam team: String) -> Bool {
        canManageGuests
            && !isGuestActionLoading
            && liveTeamAPlayers != nil && liveTeamBPlayers != nil
            && occupiedCount(forTeam: team) < perTeamCapacity
            && liveSpotsLeft > 0
    }

    func openAddGuest(team: String) {
        guard canAddGuest(toTeam: team) else { return }
        guestName = ""
        addGuestError = nil
        guestSheetTeam = team
    }

    func dismissAddGuest() {
        guard !isGuestActionLoading else { return }
        guestSheetTeam = nil
        guestName = ""
        addGuestError = nil
    }

    func updateGuestName(_ name: String) {
        guestName = String(name.prefix(WhatsAppGuest.maxNameLength))
    }

    /// Reserves the spot. On success the sheet closes and Firestore applies the
    /// new lineup; on failure the sheet stays open with a readable message.
    func addGuest() async {
        guard let team = guestSheetTeam, canManageGuests, !isGuestActionLoading else { return }
        isGuestActionLoading = true
        addGuestError = nil
        do {
            try await addGuestUseCase.execute(matchId: match.id, name: guestName, team: team)
            isGuestActionLoading = false
            guestSheetTeam = nil
            guestName = ""
            guestChangeSuccess = .added(UUID())
        } catch {
            isGuestActionLoading = false
            guard !error.isCancellation else { return }
            addGuestError = Self.message(for: error)
        }
    }

    /// Removes exactly `guest.id` (names are not unique).
    func removeGuest(_ guest: WhatsAppGuest) async {
        guard canManageGuests, !isGuestActionLoading else { return }
        isGuestActionLoading = true
        removeGuestError = nil
        do {
            try await removeGuestUseCase.execute(matchId: match.id, guestId: guest.id)
            guestChangeSuccess = .removed(UUID())
        } catch {
            if !error.isCancellation {
                removeGuestError = Self.message(for: error)
            }
        }
        isGuestActionLoading = false
    }

    func clearRemoveGuestError() { removeGuestError = nil }

    static func message(for error: Error) -> String {
        switch WhatsAppGuestChangeError.from(error) {
        case .slotTaken: return L10n.AdminMatchDetail.guestSlotTaken
        case .generic: return L10n.AdminMatchDetail.guestError
        }
    }
}
