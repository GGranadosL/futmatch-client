import CoreData
import Foundation
import SharedModels
import NetworkFramework
import FMDesignSystem

// MARK: - AdminDependencyFactory

/// Wires together the repositories, use cases, and view models for the admin
/// panel. This is the only place allowed to instantiate concrete types for the
/// feature.
public struct AdminDependencyFactory {

    /// Which field list this factory's screens load. The admin panel passes
    /// `.all`; everything else (organizer home, previews) keeps `.assigned`.
    let fieldListScope: FieldListScope

    public init(fieldListScope: FieldListScope = .assigned) {
        self.fieldListScope = fieldListScope
    }

    /// Registers `FMImageLoader`'s fallback for bare Cloudinary image keys
    /// (field photos), which need to go through the authenticated
    /// `GET /fields/image/{key}` redirect rather than a plain URL fetch.
    /// Call once at app launch — same shape as `FieldImageLoader.load`, which
    /// this replaces now that all field-image call sites share one loader.
    public static func registerImageDataFetcher() {
        Task {
            await FMImageLoader.shared.setDataFetcher { imagePath in
                try? await APIClient.shared.downloadData(
                    endpoint: FieldEndpoint.getImage(imageName: imagePath)
                )
            }
        }
    }

    // MARK: - Repositories

    func makeAdminDashboardRepository() -> AdminDashboardRepositoryProtocol {
        AdminDashboardRepository(
            fieldService: makeFieldService(),
            matchRepository: makeAdminMatchRepository(),
            fieldScope: fieldListScope
        )
    }

    // MARK: - Use Cases

    func makeFetchAdminDashboardUseCase() -> FetchAdminDashboardUseCaseProtocol {
        FetchAdminDashboardUseCase(repository: makeAdminDashboardRepository())
    }

    // MARK: - View Models

    @MainActor
    func makeAdminHomeViewModel() -> AdminHomeViewModel {
        AdminHomeViewModel(fetchDashboardUseCase: makeFetchAdminDashboardUseCase())
    }

    // MARK: - Fields

    func makeFieldService() -> FieldServiceProtocol {
        FieldService()
    }

    func makeFieldRepository() -> FieldRepositoryProtocol {
        FieldRepository(service: makeFieldService())
    }

    func makeCreateFieldUseCase() -> CreateFieldUseCaseProtocol {
        CreateFieldUseCase(repository: makeFieldRepository())
    }

    func makeFieldAttributeCatalogRepository() -> FieldAttributeCatalogRepositoryProtocol {
        FieldAttributeCatalogRemoteConfigRepository()
    }

    /// Public — PlayerFeature reuses this to resolve the same field/footwear
    /// catalog when displaying match details, so both features always agree
    /// on the same Remote Config-backed values.
    public func makeFetchFieldAttributeCatalogsUseCase() -> FetchFieldAttributeCatalogsUseCaseProtocol {
        FetchFieldAttributeCatalogsUseCase(repository: makeFieldAttributeCatalogRepository())
    }

    @MainActor
    func makeNewFieldViewModel() -> NewFieldViewModel {
        NewFieldViewModel(
            createFieldUseCase: makeCreateFieldUseCase(),
            fetchCatalogsUseCase: makeFetchFieldAttributeCatalogsUseCase()
        )
    }

    func makeUpdateFieldUseCase() -> UpdateFieldUseCaseProtocol {
        UpdateFieldUseCase(repository: makeFieldRepository())
    }

    @MainActor
    func makeEditFieldViewModel(field: AdminFieldItem) -> EditFieldViewModel {
        EditFieldViewModel(
            field: field,
            updateFieldUseCase: makeUpdateFieldUseCase(),
            fetchCatalogsUseCase: makeFetchFieldAttributeCatalogsUseCase()
        )
    }

    // MARK: - Field management (delete, link location, id-name catalog)

    public func makeDeleteFieldUseCase() -> DeleteFieldUseCaseProtocol {
        DeleteFieldUseCase(repository: makeFieldRepository())
    }

    public func makeLinkLocationUseCase() -> LinkLocationUseCaseProtocol {
        LinkLocationUseCase(repository: makeFieldRepository())
    }

    public func makeFetchFieldIdNamesUseCase() -> FetchFieldIdNamesUseCaseProtocol {
        FetchFieldIdNamesUseCase(repository: makeFieldRepository())
    }

    // MARK: - Field Images

    func makeUploadFieldImageUseCase() -> UploadFieldImageUseCaseProtocol {
        UploadFieldImageUseCase(repository: makeFieldRepository())
    }

    func makeReplaceFieldImageUseCase() -> ReplaceFieldImageUseCaseProtocol {
        ReplaceFieldImageUseCase(repository: makeFieldRepository())
    }

    func makeDeleteFieldImageUseCase() -> DeleteFieldImageUseCaseProtocol {
        DeleteFieldImageUseCase(repository: makeFieldRepository())
    }

    @MainActor
    func makeFieldImagesViewModel(field: AdminFieldItem, maxImages: Int) -> FieldImagesViewModel {
        FieldImagesViewModel(
            field: field,
            maxImages: maxImages,
            uploadUseCase: makeUploadFieldImageUseCase(),
            replaceUseCase: makeReplaceFieldImageUseCase(),
            deleteUseCase: makeDeleteFieldImageUseCase()
        )
    }

    // MARK: - Fields List

    func makeAdminFieldsRepository() -> AdminFieldsRepositoryProtocol {
        AdminFieldsRepository(service: makeFieldService(), scope: fieldListScope)
    }

    func makeFetchAdminFieldsUseCase() -> FetchAdminFieldsUseCaseProtocol {
        FetchAdminFieldsUseCase(repository: makeAdminFieldsRepository())
    }

    @MainActor
    func makeAdminFieldsViewModel(context: NSManagedObjectContext? = nil) -> AdminFieldsViewModel {
        let cacheRepo = context.map { AdminFieldsCoreDataCacheRepository(context: $0) }
        return AdminFieldsViewModel(
            fetchFieldsUseCase: makeFetchAdminFieldsUseCase(),
            cacheRepo: cacheRepo
        )
    }

    // MARK: - Locations

    func makeLocationRepository(context: NSManagedObjectContext) -> LocationRepositoryProtocol {
        LocationRepository(context: context)
    }

    func makeFetchLocationsUseCase(context: NSManagedObjectContext) -> FetchLocationsUseCaseProtocol {
        FetchLocationsUseCase(repository: makeLocationRepository(context: context))
    }

    func makeGetLocationUseCase(context: NSManagedObjectContext) -> GetLocationUseCaseProtocol {
        GetLocationUseCase(repository: makeLocationRepository(context: context))
    }

    func makeCreateLocationUseCase(context: NSManagedObjectContext) -> CreateLocationUseCaseProtocol {
        CreateLocationUseCase(repository: makeLocationRepository(context: context))
    }

    func makeUpdateLocationUseCase(context: NSManagedObjectContext) -> UpdateLocationUseCaseProtocol {
        UpdateLocationUseCase(repository: makeLocationRepository(context: context))
    }

    func makeDeleteLocationUseCase(context: NSManagedObjectContext) -> DeleteLocationUseCaseProtocol {
        DeleteLocationUseCase(repository: makeLocationRepository(context: context))
    }

    func makeLocationCatalogRepository() -> LocationCatalogRepositoryProtocol {
        LocationCatalogRemoteConfigRepository()
    }

    func makeFetchLocationCatalogUseCase() -> FetchLocationCatalogUseCaseProtocol {
        FetchLocationCatalogUseCase(repository: makeLocationCatalogRepository())
    }

    @MainActor
    func makeNewLocationViewModel(context: NSManagedObjectContext) -> NewLocationViewModel {
        NewLocationViewModel(
            geocodingService: NominatimGeocodingService(),
            createLocationUseCase: makeCreateLocationUseCase(context: context),
            fetchCatalogUseCase: makeFetchLocationCatalogUseCase(),
            currentLocationProvider: makeCurrentLocationService()
        )
    }

    @MainActor
    func makeCurrentLocationService() -> CurrentLocationProviding {
        CurrentLocationService(makeLocationManager: { CoreLocationManager() })
    }

    // MARK: - Matches

    func makeMatchAdminService() -> MatchAdminServiceProtocol {
        MatchAdminService()
    }

    func makeAdminMatchRepository() -> AdminMatchRepositoryProtocol {
        AdminMatchRepository(service: makeMatchAdminService())
    }

    func makeFetchAdminMatchesUseCase() -> FetchMatchesListUseCaseProtocol {
        FetchAdminMatchesUseCase(repository: makeAdminMatchRepository())
    }

    func makeMatchOrganizerService() -> MatchOrganizerServiceProtocol {
        MatchOrganizerService()
    }

    func makeOrganizerMatchRepository() -> OrganizerMatchRepositoryProtocol {
        OrganizerMatchRepository(service: makeMatchOrganizerService())
    }

    func makeFetchOrganizerMatchesUseCase() -> FetchMatchesListUseCaseProtocol {
        FetchOrganizerMatchesUseCase(repository: makeOrganizerMatchRepository())
    }

    func makeCreateMatchUseCase() -> CreateMatchUseCaseProtocol {
        CreateMatchUseCase(repository: makeAdminMatchRepository())
    }

    @MainActor
    func makeAdminMatchesViewModel() -> AdminMatchesViewModel {
        AdminMatchesViewModel(fetchUseCase: makeFetchAdminMatchesUseCase())
    }

    @MainActor
    func makeOrganizerMatchesViewModel() -> AdminMatchesViewModel {
        AdminMatchesViewModel(fetchUseCase: makeFetchOrganizerMatchesUseCase())
    }

    func makeFetchMatchTemplatesUseCase() -> FetchMatchTemplatesUseCaseProtocol {
        FetchMatchTemplatesUseCase(repository: makeAdminMatchRepository())
    }

    func makeDeleteMatchTemplateUseCase() -> DeleteMatchTemplateUseCaseProtocol {
        DeleteMatchTemplateUseCase(repository: makeAdminMatchRepository())
    }

    @MainActor
    func makeMatchTemplatesViewModel() -> MatchTemplatesViewModel {
        MatchTemplatesViewModel(
            fetchTemplatesUseCase: makeFetchMatchTemplatesUseCase(),
            deleteTemplateUseCase: makeDeleteMatchTemplateUseCase()
        )
    }

    @MainActor
    func makeNewMatchViewModel(context: NSManagedObjectContext, template: MatchTemplate? = nil) -> NewMatchViewModel {
        NewMatchViewModel(
            template: template,
            createMatchUseCase: makeCreateMatchUseCase(),
            fetchFieldIdNamesUseCase: makeFetchFieldIdNamesUseCase(),
            fetchOrganizersUseCase: makeFetchOrganizersUseCase(),
            fetchTeamCatalogUseCase: makeFetchTeamCatalogUseCase(context: context),
            fetchPricingEstimateUseCase: makeFetchPricingEstimateUseCase(),
            fetchCustomPricingUseCase: makeFetchCustomPricingUseCase()
        )
    }

    // MARK: - Team catalog

    func makeTeamService() -> TeamServiceProtocol {
        TeamService()
    }

    func makeTeamCatalogRepository() -> TeamCatalogRepositoryProtocol {
        TeamCatalogRepository(service: makeTeamService())
    }

    func makeTeamCatalogCacheRepository(context: NSManagedObjectContext) -> TeamCatalogCacheRepositoryProtocol {
        TeamCatalogCoreDataCacheRepository(context: context)
    }

    func makeFetchTeamCatalogUseCase(context: NSManagedObjectContext) -> FetchTeamCatalogUseCaseProtocol {
        FetchTeamCatalogUseCase(
            repository: makeTeamCatalogRepository(),
            cache: makeTeamCatalogCacheRepository(context: context)
        )
    }

    // MARK: - Organizers

    func makeUserService() -> UserServiceProtocol {
        UserService()
    }

    func makeOrganizerRepository() -> OrganizerRepositoryProtocol {
        OrganizerRepository(service: makeUserService())
    }

    public func makeFetchOrganizersUseCase() -> FetchOrganizersUseCaseProtocol {
        FetchOrganizersUseCase(repository: makeOrganizerRepository())
    }

    // MARK: - Pricing

    private func makePricingRepository() -> PricingRepositoryProtocol {
        PricingRepository(service: PricingService())
    }

    public func makeFetchPricingEstimateUseCase() -> FetchPricingEstimateUseCaseProtocol {
        FetchPricingEstimateUseCase(repository: makePricingRepository())
    }

    public func makeFetchCustomPricingUseCase() -> FetchCustomPricingUseCaseProtocol {
        FetchCustomPricingUseCase(repository: makePricingRepository())
    }

    // MARK: - Match Detail

    func makeAdminMatchPlayersListener() -> AdminMatchPlayersListenerProtocol {
        FirestoreAdminMatchPlayersRepository()
    }

    func makeSubscribeAdminMatchPlayersUseCase() -> SubscribeAdminMatchPlayersUseCaseProtocol {
        SubscribeAdminMatchPlayersUseCase(repository: makeAdminMatchPlayersListener())
    }

    func makeUpdateAdminMatchUseCase() -> UpdateAdminMatchUseCaseProtocol {
        UpdateAdminMatchUseCase(repository: makeAdminMatchRepository())
    }

    func makeCancelAdminMatchUseCase() -> CancelAdminMatchUseCaseProtocol {
        CancelAdminMatchUseCase(repository: makeAdminMatchRepository())
    }

    func makeFetchAdminMatchPlayersUseCase() -> FetchAdminMatchPlayersUseCaseProtocol {
        FetchAdminMatchPlayersUseCase(repository: makeAdminMatchRepository())
    }

    func makeRebalanceTeamsUseCase() -> RebalanceTeamsUseCaseProtocol {
        RebalanceTeamsUseCase(repository: makeAdminMatchRepository())
    }

    @MainActor
    func makeAdminMatchDetailViewModel(match: AdminMatch) -> AdminMatchDetailViewModel {
        AdminMatchDetailViewModel(
            match: match,
            fetchFieldsUseCase: makeFetchAdminFieldsUseCase(),
            subscribeUseCase: makeSubscribeAdminMatchPlayersUseCase(),
            cancelUseCase: makeCancelAdminMatchUseCase(),
            fetchPlayersUseCase: makeFetchAdminMatchPlayersUseCase(),
            rebalanceUseCase: makeRebalanceTeamsUseCase(),
            addGuestUseCase: makeAddWhatsAppGuestUseCase(),
            removeGuestUseCase: makeRemoveWhatsAppGuestUseCase(),
            // `.all` is the ADMIN-only scope (AdminPanel); organizers browse
            // their assigned fields and only see guests. The backend re-checks ADMIN.
            isAdmin: fieldListScope == .all
        )
    }

    func makeAddWhatsAppGuestUseCase() -> AddWhatsAppGuestUseCaseProtocol {
        AddWhatsAppGuestUseCase(
            repository: makeAdminMatchRepository(),
            defaultName: L10n.AdminMatchDetail.guestDefaultName
        )
    }

    func makeRemoveWhatsAppGuestUseCase() -> RemoveWhatsAppGuestUseCaseProtocol {
        RemoveWhatsAppGuestUseCase(repository: makeAdminMatchRepository())
    }

    func makeCompleteMatchUseCase() -> CompleteMatchUseCaseProtocol {
        CompleteMatchUseCase(repository: makeAdminMatchRepository())
    }

    @MainActor
    func makeMatchSupervisionViewModel(match: AdminMatch) -> MatchSupervisionViewModel {
        MatchSupervisionViewModel(
            match: match,
            subscribeUseCase: makeSubscribeAdminMatchPlayersUseCase(),
            completeUseCase: makeCompleteMatchUseCase(),
            fetchDetailUseCase: makeFetchAdminMatchPlayersUseCase()
        )
    }

    @MainActor
    func makeEditMatchViewModel(match: AdminMatch, context: NSManagedObjectContext) -> EditMatchViewModel {
        EditMatchViewModel(
            match: match,
            updateUseCase: makeUpdateAdminMatchUseCase(),
            fetchFieldIdNamesUseCase: makeFetchFieldIdNamesUseCase(),
            fetchTeamCatalogUseCase: makeFetchTeamCatalogUseCase(context: context)
        )
    }

    // MARK: - Desktop Enrollment

    func makeDesktopDeviceService() -> DesktopDeviceServiceProtocol {
        DesktopDeviceService()
    }

    func makeDesktopEnrollmentRepository() -> DesktopEnrollmentRepositoryProtocol {
        DesktopEnrollmentRepository(service: makeDesktopDeviceService())
    }

    func makeFetchDesktopEnrollmentDetailsUseCase() -> FetchDesktopEnrollmentDetailsUseCaseProtocol {
        FetchDesktopEnrollmentDetailsUseCase(repository: makeDesktopEnrollmentRepository())
    }

    func makeApproveDesktopEnrollmentUseCase() -> ApproveDesktopEnrollmentUseCaseProtocol {
        ApproveDesktopEnrollmentUseCase(repository: makeDesktopEnrollmentRepository())
    }

    @MainActor
    func makeDesktopEnrollmentViewModel() -> DesktopEnrollmentViewModel {
        DesktopEnrollmentViewModel(
            fetchDetailsUseCase: makeFetchDesktopEnrollmentDetailsUseCase(),
            approveUseCase: makeApproveDesktopEnrollmentUseCase()
        )
    }

    @MainActor
    func makeEditLocationViewModel(location: AdminLocation, context: NSManagedObjectContext) -> EditLocationViewModel {
        EditLocationViewModel(
            location: location,
            geocodingService: NominatimGeocodingService(),
            updateLocationUseCase: makeUpdateLocationUseCase(context: context),
            fetchCatalogUseCase: makeFetchLocationCatalogUseCase()
        )
    }
}

// MARK: - Admin users

extension AdminDependencyFactory {
    func makeAdminUsersService() -> AdminUsersServiceProtocol {
        AdminUsersService()
    }

    func makeAdminUsersRepository() -> AdminUsersRepositoryProtocol {
        AdminUsersRepository(service: makeAdminUsersService())
    }

    @MainActor
    public func makeAdminUsersViewModel() -> AdminUsersViewModel {
        AdminUsersViewModel(fetchUsersUseCase: FetchAdminUsersUseCase(repository: makeAdminUsersRepository()))
    }

    @MainActor
    public func makeAdminUserProfileViewModel(userId: String, currentUserId: String?) -> AdminUserProfileViewModel {
        let repository = makeAdminUsersRepository()
        return AdminUserProfileViewModel(
            userId: userId,
            currentUserId: currentUserId,
            fetchDetailUseCase: FetchAdminUserDetailUseCase(repository: repository),
            updateAccessUseCase: UpdateAdminUserAccessUseCase(repository: repository)
        )
    }

    @MainActor
    public func makeAdminUserPaymentsViewModel(userId: String) -> AdminUserPaymentsViewModel {
        AdminUserPaymentsViewModel(
            userId: userId,
            fetchPaymentsUseCase: FetchAdminUserPaymentsUseCase(repository: makeAdminUsersRepository())
        )
    }
}

// MARK: - Operational notifications

extension AdminDependencyFactory {
    func makeOperationalNotificationRepository() -> OperationalNotificationRepositoryProtocol {
        OperationalNotificationRepository(service: OperationalNotificationService())
    }

    /// One per signed-in session; inject it with `.environment(\.operationalNotificationsStore, …)`.
    @MainActor
    public func makeOperationalNotificationsStore() -> OperationalNotificationsStore {
        OperationalNotificationsStore(
            fetchCountUseCase: FetchOperationalUnreadCountUseCase(repository: makeOperationalNotificationRepository())
        )
    }

    @MainActor
    func makeOperationalNotificationsViewModel(
        inbox: OperationalInbox,
        store: OperationalNotificationsStore
    ) -> OperationalNotificationsViewModel {
        let repository = makeOperationalNotificationRepository()
        return OperationalNotificationsViewModel(
            inbox: inbox,
            store: store,
            openInboxUseCase: OpenOperationalInboxUseCase(repository: repository),
            deleteUseCase: DeleteOperationalNotificationUseCase(repository: repository),
            findMatchUseCase: FindOperationalMatchUseCase(
                adminMatches: makeFetchAdminMatchesUseCase(),
                organizerMatches: makeFetchOrganizerMatchesUseCase()
            ),
            matchUnavailableMessage: L10n.OperationalNotifications.matchUnavailable
        )
    }
}
