import SwiftUI
import FMDesignSystem
import SharedModels
import AdminFeature

/// Main Home screen showing greeting, next game, suggested games, and last match
struct HomeContentView: View {
    @EnvironmentObject private var homeViewModel: HomeViewModel
    @EnvironmentObject private var reservedViewModel: ReservedMatchesViewModel
    @EnvironmentObject private var notificationsViewModel: NotificationsViewModel
    @EnvironmentObject private var userSession: UserSession
    @Binding var selectedTab: HomeTab
    @Binding var navigationPath: NavigationPath
    var onLogout: (() -> Void)?
    var isDemoMode: Bool = false
    /// Changes when a push is about to open a hub: close what Home pushed.
    var resetToken: Int = 0
    @Environment(\.operationalNotificationsStore) private var operationalStore

    @State private var showNotifications = false
    @State private var showAdmin = false
    @State private var showOrganizer = false
    @State private var isLoadingLastMatchDetail = false
    /// Next match whose directions button was tapped; drives the Apple/Google Maps picker.
    @State private var directionsMatch: MatchItem?

    /// `ADMIN` and `ORGANIZER` users see the admin-panel button next to the bell,
    /// unless `admin_feature_enabled` Remote Config flag is set to false.
    private var isAdmin: Bool {
        guard AdminRemoteConfig().isAdminFeatureEnabled else { return false }
        let role = userSession.currentUser?.userRole
        return role == .administrator || role == .organizer
    }

    private var isOrganizer: Bool {
        userSession.currentUser?.userRole == .organizer
    }

    private var nextMatch: MatchItem? { reservedViewModel.nextMatch }

    var body: some View {
        VStack(spacing: 0) {
            headerBar

            if homeViewModel.loadFailed {
                FMFullScreenError(
                    title: homeViewModel.loadErrorTitle ?? L10n.ErrorOverlay.title,
                    message: homeViewModel.loadErrorMessage ?? L10n.ErrorOverlay.fullScreenMessage,
                    retryTitle: L10n.Common.retry,
                    onRetry: {
                        Task {
                            async let home: Void = homeViewModel.load()
                            async let reserved: Void = reservedViewModel.load()
                            _ = await (home, reserved)
                        }
                    }
                )
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        greetingSection
                        nextGameSection
                        suggestedGamesSection
                        if homeViewModel.isRankingEnabled {
                            rankingSection
                        } else {
                            lastMatchSection
                        }
                    }
                    .padding(.bottom, FMTabBar.contentBreathingSpace)
                }
                .refreshable {
                    // Use an unstructured Task so the network requests aren't cancelled
                    // when `.task(id: effectiveProfileImageUrl)` in HomeContainerView
                    // restarts due to profileImageUrl changing mid-load.
                    await Task {
                        async let home: Void = homeViewModel.load()
                        async let reserved: Void = reservedViewModel.load()
                        _ = await (home, reserved)
                    }.value
                }
            }
        }
        .background(FMColors.background)
        .fmToast(
            homeViewModel.refreshErrorMessage ?? L10n.ErrorOverlay.refreshMessage,
            isPresented: $homeViewModel.refreshFailed,
            style: .error
        )
        .navigationDestination(isPresented: $showNotifications) {
            NotificationsView(navigationPath: $navigationPath)
                .environmentObject(notificationsViewModel)
        }
        .navigationDestination(isPresented: $showAdmin) {
            AdminPanelView()
        }
        .navigationDestination(isPresented: $showOrganizer) {
            OrganizerHomeView()
        }
        .onChange(of: resetToken) { _ in
            showNotifications = false
            showAdmin = false
            showOrganizer = false
        }
        .onChange(of: showAdmin) { isShowing in
            guard !isShowing else { return }
            Task {
                async let home: Void = homeViewModel.load()
                async let reserved: Void = reservedViewModel.load()
                _ = await (home, reserved)
            }
        }
        .onChange(of: showOrganizer) { isShowing in
            guard !isShowing else { return }
            Task {
                async let home: Void = homeViewModel.load()
                async let reserved: Void = reservedViewModel.load()
                _ = await (home, reserved)
            }
        }
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack(spacing: 4) {
            FMBrandLogo()

            Spacer()

            headerActions
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    /// On iOS 26+ both actions live inside a single Liquid Glass capsule (like
    /// the Photos app toolbar), each labelled with its title. On older OSes the
    /// buttons render plainly over the solid background.
    @ViewBuilder
    private var headerActions: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 8) {
                HStack(spacing: 8) {
                    if isAdmin {
                        adminButton
                            .glassEffect(.regular.interactive(), in: .capsule)
                    }
                    notificationsButton
                        .glassEffect(.regular.interactive(), in: .capsule)
                }
            }
        } else {
            HStack(spacing: 8) {
                if isAdmin { adminButton }
                notificationsButton
            }
        }
    }

    private var adminButton: some View {
        Button {
            if isOrganizer { showOrganizer = true } else { showAdmin = true }
        } label: {
            Image("admin_panel_settings", bundle: .main)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 22)
                .foregroundColor(FMColors.primary)
                .overlay(alignment: .topTrailing) {
                    if let operationalStore {
                        OperationalPendingDot(store: operationalStore, inbox: isOrganizer ? .organizer : .admin)
                            .offset(x: 5, y: -3)
                    }
                }
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
    }

    private var notificationsButton: some View {
        Button {
            showNotifications = true
        } label: {
            ZStack(alignment: .topTrailing) {
                Image("notifications", bundle: .main)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)

                if notificationsViewModel.unreadCount > 0 {
                    Text(notificationsViewModel.unreadCount > 99 ? "99+" : "\(notificationsViewModel.unreadCount)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 4)
                        .frame(minWidth: 16, minHeight: 16)
                        .background(FMColors.error)
                        .clipShape(Capsule())
                        .offset(x: 8, y: -6)
                }
            }
            .foregroundColor(FMColors.onSurface)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
    }

    // MARK: - Greeting Section

    private var greetingSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.greeting(homeViewModel.greetingName))
                    .font(FMTypography.headlineMedium)
                    .foregroundColor(FMColors.onBackground)

                Text(homeViewModel.level.displayName)
                    .font(FMTypography.bodyMedium)
                    .foregroundColor(FMColors.onSurfaceVariant)
            }

            Spacer()

            FMRatingBadge(score: homeViewModel.averageScore, label: L10n.rating)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
    }

    // MARK: - Next Game Section

    /// "Today" / "Tomorrow", otherwise the short date. Shared by Next Game and Suggested Games.
    private func matchDayLabel(for match: MatchItem) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(match.startDate) {
            return L10n.NextGame.today
        } else if calendar.isDateInTomorrow(match.startDate) {
            return L10n.NextGame.tomorrow
        }
        return match.date
    }

    private var nextGameSection: some View {
        Group {
            if let match = nextMatch {
                FMNextGameCard(
                    title: L10n.NextGame.title,
                    liveLabel: match.isOngoing() ? L10n.NextGame.inProgress : nil,
                    dateLabel: matchDayLabel(for: match),
                    time: MatchFormatters.timeLabel(match.startDate),
                    address: match.location,
                    fieldName: match.venueName,
                    detailLabel: L10n.NextGame.viewDetail,
                    directionsLabel: L10n.NextGame.directions,
                    fieldImageUrl: match.fieldImageUrl,
                    onDetailTap: {
                        navigationPath.append(match)
                    },
                    onDirectionsTap: {
                        // Only one maps app to choose from: skip the picker.
                        if MatchDirections.isGoogleMapsInstalled {
                            directionsMatch = match
                        } else {
                            MatchDirections.openInAppleMaps(
                                venueName: match.venueName,
                                address: match.location,
                                coordinate: match.coordinate
                            )
                        }
                    }
                )
                .confirmationDialog(
                    L10n.MatchDetail.openInMapsTitle,
                    isPresented: Binding(
                        get: { directionsMatch != nil },
                        set: { if !$0 { directionsMatch = nil } }
                    ),
                    titleVisibility: .visible,
                    presenting: directionsMatch
                ) { target in
                    Button(L10n.MatchDetail.openAppleMaps) {
                        MatchDirections.openInAppleMaps(
                            venueName: target.venueName,
                            address: target.location,
                            coordinate: target.coordinate
                        )
                    }
                    Button(L10n.MatchDetail.openGoogleMaps) {
                        MatchDirections.openInGoogleMaps(
                            venueName: target.venueName,
                            address: target.location,
                            coordinate: target.coordinate
                        )
                    }
                }
            } else if reservedViewModel.isLoading && !reservedViewModel.hasLoaded {
                FMNextGameCardSkeleton()
                    .disabled(true)
            } else {
                FMEmptyStateCard(
                    icon: "calendar",
                    message: L10n.NextGame.empty,
                    actionLabel: L10n.NextGame.joinMatch,
                    onActionTap: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            selectedTab = .matches
                        }
                    }
                )
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Suggested Games Section

    private var suggestedGamesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.SuggestedGames.title)
                .font(FMTypography.titleLarge)
                .foregroundColor(FMColors.onBackground)
                .padding(.horizontal, 24)

            let enrolledIds = Set(reservedViewModel.myMatches.filter(\.isUpcoming).map(\.id))
            let suggestions = homeViewModel.visibleSuggestions(excluding: enrolledIds)
            // Skeleton only before the first answer (no cache, no finished load).
            // Once we know the list is empty, a refresh keeps the empty state.
            let isLoading = homeViewModel.isLoading && !homeViewModel.hasData && suggestions.isEmpty

            if isLoading {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(0..<3, id: \.self) { _ in FMGameCardSkeleton() }
                    }
                    .padding(.horizontal, 24)
                }
                .disabled(true)
            } else if suggestions.isEmpty {
                FMEmptyStateCard(
                    icon: "soccerball",
                    message: L10n.SuggestedGames.empty
                )
                .padding(.horizontal, 24)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(suggestions) { match in
                            FMGameCard(
                                venueName: match.venueName,
                                price: match.price,
                                timeRange: match.timeRange,
                                dateLabel: matchDayLabel(for: match),
                                fieldImageUrl: match.fieldImageUrl,
                                onTap: {
                                    navigationPath.append(match)
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
    }

    // MARK: - Ranking Section

    /// Replaces Last Match when `home_ranking_enabled` is on, with the same header style.
    private var rankingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.HomeRanking.sectionTitle)
                .font(FMTypography.titleLarge)
                .foregroundColor(FMColors.onBackground)
                .accessibilityAddTraits(.isHeader)

            if homeViewModel.isLoading && homeViewModel.ranking == nil {
                HomeRankingCardSkeleton()
            } else {
                HomeRankingCard(ranking: homeViewModel.ranking) {
                    guard let ranking = homeViewModel.ranking else { return }
                    navigationPath.append(RankingRoute(
                        season: homeViewModel.rankingEntrySeason,
                        communityId: ranking.community.id
                    ))
                }
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Last Match Section

    private var lastMatchSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.LastMatch.title)
                .font(FMTypography.titleLarge)
                .foregroundColor(FMColors.onBackground)

            if homeViewModel.isLoading && homeViewModel.lastMatch == nil {
                FMLastMatchSkeleton()
            } else if let last = homeViewModel.lastMatch {
                LastMatchCard(match: last, isLoading: isLoadingLastMatchDetail) {
                    // Guard against re-entry: the detail is fetched async before we
                    // navigate, so without this a rapid multi-tap would queue several
                    // Tasks and push the detail screen N times. Set the flag
                    // synchronously (before the Task's first await) so it blocks
                    // subsequent taps immediately.
                    guard !isLoadingLastMatchDetail else { return }
                    isLoadingLastMatchDetail = true
                    Task {
                        defer { isLoadingLastMatchDetail = false }
                        if let detail = await homeViewModel.fetchLastMatchDetail() {
                            navigationPath.append(detail)
                        }
                    }
                }
            } else {
                FMEmptyStateCard(
                    icon: "soccerball",
                    message: L10n.LastMatch.empty,
                    actionLabel: L10n.LastMatch.emptyAction,
                    onActionTap: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            selectedTab = .matches
                        }
                    }
                )
            }
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Preview
#Preview {
    let factory = PlayerDependencyFactory()
    HomeContentView(selectedTab: .constant(.home), navigationPath: .constant(NavigationPath()))
        .environmentObject(HomeViewModel())
        .environmentObject(ReservedMatchesViewModel(fetchMyMatchesUseCase: factory.makeFetchMyMatchesUseCase()))
}

/// Dot on the admin button while the role's operational inbox has unread notices.
/// The button itself stays visible by role, whatever the count.
private struct OperationalPendingDot: View {
    @ObservedObject var store: OperationalNotificationsStore
    let inbox: OperationalInbox

    var body: some View {
        if store.hasUnread(inbox) {
            Circle()
                .fill(FMColors.error)
                .frame(width: 9, height: 9)
                .overlay(Circle().stroke(FMColors.background, lineWidth: 1.5))
                .accessibilityLabel(L10n.Notifications.pendingOperationalNotices)
        }
    }
}
