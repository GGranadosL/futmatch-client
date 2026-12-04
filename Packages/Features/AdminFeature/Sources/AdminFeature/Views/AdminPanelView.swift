import CoreData
import SwiftUI
import FMDesignSystem
import SharedModels

// MARK: - AdminPanelView

/// Admin home screen. Reached from the admin button in the player home header
/// (only visible to users with `UserRole.administrator`). The top-right button
/// returns to the player view.
public struct AdminPanelView: View {
    @EnvironmentObject private var userSession: UserSession
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var context
    @StateObject private var viewModel: AdminHomeViewModel
    @State private var showNewField = false
    @State private var showFields = false
    @State private var showNewLocation = false
    @State private var showLocationsList = false
    @State private var showNewMatch = false
    @State private var showMatchesList = false
    @State private var locations: [AdminLocation] = []
    @State private var selectedMatch: AdminMatch? = nil
    @State private var showDesktopScanner = false
    @State private var showUsers = false
    @State private var showNotifications = false
    @Environment(\.operationalNotificationsStore) private var notificationsStore

    private let factory: AdminDependencyFactory
    private let remoteConfig: AdminRemoteConfigProtocol

    public init(remoteConfig: AdminRemoteConfigProtocol = AdminRemoteConfig()) {
        // The panel is admin-only, so it lists every field, not just the ones this user created.
        let factory = AdminDependencyFactory(fieldListScope: .all)
        self.factory = factory
        self.remoteConfig = remoteConfig
        _viewModel = StateObject(wrappedValue: factory.makeAdminHomeViewModel())
    }

    public var body: some View {
        VStack(spacing: 0) {
            headerBar

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    greetingSection
                    actionsSection
                    statsCarousel
                    upcomingMatchesSection
                }
                .padding(.bottom, 32)
            }
        }
        .background(FMColors.background.ignoresSafeArea())
        .navigationBarHidden(true)
        .modifier(HideTabBarModifier())
        .navigationDestination(isPresented: $showNewField) {
            NewFieldView(
                viewModel: factory.makeNewFieldViewModel(),
                onCreated: {
                    Task {
                        await viewModel.load()
                        showNewField = false
                    }
                }
            )
            .modifier(HideTabBarModifier())
        }
        .navigationDestination(isPresented: $showNewLocation) {
            NewLocationView(
                viewModel: factory.makeNewLocationViewModel(context: context),
                onCreated: {
                    Task {
                        await loadLocations()
                        showNewLocation = false
                    }
                }
            )
            .modifier(HideTabBarModifier())
        }
        .navigationDestination(isPresented: $showNewMatch) {
            MatchTemplatesView(
                viewModel: factory.makeMatchTemplatesViewModel(),
                factory: factory,
                onCreated: {
                    Task {
                        await viewModel.load()
                        showNewMatch = false
                    }
                }
            )
            .modifier(HideTabBarModifier())
        }
        .navigationDestination(isPresented: $showFields) {
            AdminFieldsListView(
                viewModel: factory.makeAdminFieldsViewModel(context: context),
                factory: factory,
                remoteConfig: AdminRemoteConfig()
            )
            .modifier(HideTabBarModifier())
        }
        .navigationDestination(isPresented: $showLocationsList) {
            AdminLocationsListView(factory: factory, context: context)
                .modifier(HideTabBarModifier())
        }
        .navigationDestination(isPresented: $showMatchesList) {
            AdminMatchesListView(
                viewModel: factory.makeAdminMatchesViewModel(),
                factory: factory
            )
            .modifier(HideTabBarModifier())
        }
        .navigationDestination(isPresented: Binding(
            get: { selectedMatch != nil },
            set: { if !$0 { selectedMatch = nil } }
        )) {
            if let match = selectedMatch {
                AdminMatchDetailView(
                    viewModel: factory.makeAdminMatchDetailViewModel(match: match),
                    factory: factory
                )
                .modifier(HideTabBarModifier())
            }
        }
        .navigationDestination(isPresented: $showNotifications) {
            if let notificationsStore {
                OperationalNotificationsHubView(inbox: .admin, store: notificationsStore)
            }
        }
        .navigationDestination(isPresented: $showUsers) {
            AdminUsersListView(viewModel: factory.makeAdminUsersViewModel(), factory: factory)
                .modifier(HideTabBarModifier())
        }
        .fullScreenCover(isPresented: $showDesktopScanner) {
            DesktopEnrollmentScannerView(viewModel: factory.makeDesktopEnrollmentViewModel())
        }
        .task {
            await viewModel.load()
            await loadLocations()
        }
    }

    private func loadLocations() async {
        let useCase = factory.makeFetchLocationsUseCase(context: context)
        if let result = try? await useCase.execute() {
            locations = result
        }
    }

    // MARK: - Header

    private var headerBar: some View {
        ZStack {
            HStack {
                FMBrandLogo()
                Spacer()
                headerActions
            }

            Text("admin")
                .font(.interBold(size: 10))
                .foregroundColor(FMColors.primary)
                .kerning(1.5)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    /// On iOS 26+ both actions share one Liquid Glass container; on older OSes
    /// they render plainly over the solid background.
    @ViewBuilder
    private var headerActions: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 8) {
                HStack(spacing: 8) {
                    if let notificationsStore {
                        OperationalBellButton(inbox: .admin, store: notificationsStore) {
                            showNotifications = true
                        }
                        .glassEffect(.regular.interactive(), in: .circle)
                    }
                    if remoteConfig.isDesktopEnrollmentEnabled {
                        desktopEnrollmentButton
                            .glassEffect(.regular.interactive(), in: .circle)
                    }
                    playerButton
                        .glassEffect(.regular.interactive(), in: .circle)
                }
            }
        } else {
            HStack(spacing: 8) {
                if let notificationsStore {
                    OperationalBellButton(inbox: .admin, store: notificationsStore) {
                        showNotifications = true
                    }
                }
                if remoteConfig.isDesktopEnrollmentEnabled { desktopEnrollmentButton }
                playerButton
            }
        }
    }

    /// Opens the QR scanner that authorizes a Futmatch Desktop installation.
    /// Admin-only by design — the backend endpoints require the ADMIN role, so
    /// this is deliberately absent from `OrganizerHomeView`.
    private var desktopEnrollmentButton: some View {
        Button {
            showDesktopScanner = true
        } label: {
            Image(systemName: "qrcode.viewfinder")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(FMColors.onSurface)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
    }

    private var playerButton: some View {
        Button {
            dismiss()
        } label: {
            Image("player_panel", bundle: .main)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundColor(FMColors.onSurface)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
    }

    // MARK: - Greeting

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(L10n.Admin.Panel.title)
                .font(FMTypography.labelSmall)
                .foregroundColor(FMColors.onSurfaceVariant)
            Text(L10n.Admin.Panel.greeting(userSession.currentUser?.name ?? ""))
                .font(FMTypography.headlineMedium)
                .foregroundColor(FMColors.onBackground)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
    }

    // MARK: - Actions

    private var actionsSection: some View {
        VStack(spacing: 12) {
            AdminActionCard(icon: "soccerball", title: L10n.Admin.ActionCard.Title.newMatch) {
                showNewMatch = true
            }
            AdminActionCard(icon: "sportscourt.fill", title: L10n.Admin.ActionCard.Title.newField) {
                showNewField = true
            }
            AdminActionCard(icon: "mappin.and.ellipse", title: L10n.Admin.ActionCard.Title.newLocation) {
                showNewLocation = true
            }
            AdminActionCard(icon: "person.2", title: L10n.AdminUsers.dashboardAction) {
                showUsers = true
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Stats Carousel

    private var statsCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                statCard(
                    icon: "calendar",
                    value: scheduledMatchesCount,
                    label: L10n.Admin.Stats.upcomingMatches
                ) {
                    showMatchesList = true
                }
                statCard(
                    icon: "sportscourt.fill",
                    value: registeredVenuesCount,
                    label: L10n.Admin.Stats.registeredFields
                ) {
                    showFields = true
                }
                statCard(
                    icon: "mappin.circle.fill",
                    value: registeredLocationsCount,
                    label: L10n.Admin.Stats.registeredLocations
                ) {
                    showLocationsList = true
                }
            }
            .padding(.horizontal, 24)
        }
    }

    private func statCard(
        icon: String,
        value: Int,
        label: String,
        onTap: (() -> Void)? = nil
    ) -> some View {
        Button {
            onTap?()
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(FMColors.primary)
                    .padding(8)
                    .background(Circle().fill(FMColors.primaryContainer))

                Text(String(format: "%02d", value))
                    .font(FMTypography.headlineSmall)
                    .foregroundColor(FMColors.onSurface)
                    .bold()

                Text(label)
                    .font(FMTypography.bodySmall)
                    .foregroundColor(FMColors.onSurfaceVariant)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(width: 110)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(FMColors.surfaceContainerLowest)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(FMColors.outlineVariant, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(onTap == nil)
    }

    // MARK: - Upcoming Matches

    private var upcomingMatchesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(L10n.Admin.UpcomingMatches.title)
                    .font(FMTypography.titleLarge)
                    .foregroundColor(FMColors.onBackground)
                Spacer()
                Button {
                    showMatchesList = true
                } label: {
                    Text(L10n.Admin.UpcomingMatches.viewAll)
                        .font(FMTypography.labelLarge)
                        .foregroundColor(FMColors.primary)
                }
            }
            .padding(.horizontal, 24)

            if upcomingMatches.isEmpty {
                FMEmptyStateCard(
                    icon: "soccerball",
                    message: L10n.AdminPanel.emptyOngoingMatches
                )
                .padding(.horizontal, 24)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(upcomingMatches) { upcomingMatch in
                        let fullMatch = ongoingFullMatches.first { $0.id == upcomingMatch.id }
                        AdminMatchRow(match: upcomingMatch, onTap: fullMatch.map { m in { selectedMatch = m } })
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }

    // MARK: - Derived State

    private var dashboard: AdminDashboard? {
        if case let .loaded(dashboard) = viewModel.state { return dashboard }
        return nil
    }

    private var scheduledMatchesCount: Int { dashboard?.scheduledMatchesCount ?? 0 }
    private var registeredVenuesCount: Int { dashboard?.registeredVenuesCount ?? 0 }
    private var registeredLocationsCount: Int { locations.count }
    private var upcomingMatches: [AdminUpcomingMatch] { dashboard?.upcomingMatches ?? [] }
    private var ongoingFullMatches: [AdminMatch] { dashboard?.ongoingFullMatches ?? [] }
}

// MARK: - Hide Tab Bar Modifier

/// Hides the system tab bar when this view is pushed onto a NavigationStack.
/// Works on iOS 16+ (deployment target).
private struct HideTabBarModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.toolbarVisibility(.hidden, for: .tabBar)
        } else {
            content.toolbar(.hidden, for: .tabBar)
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        AdminPanelView()
            .environmentObject(UserSession())
    }
}
