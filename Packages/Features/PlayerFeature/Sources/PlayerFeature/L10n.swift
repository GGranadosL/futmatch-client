import Foundation

/// Localized strings for Home
public enum L10n {
    
    // MARK: - Tabs
    public enum Tab {
        public static var home: String {
            NSLocalizedString("home.tab.home", bundle: .module, comment: "")
        }
        public static var matches: String {
            NSLocalizedString("home.tab.matches", bundle: .module, comment: "")
        }
        public static var reserved: String {
            NSLocalizedString("home.tab.reserved", bundle: .module, comment: "")
        }
        public static var profile: String {
            NSLocalizedString("home.tab.profile", bundle: .module, comment: "")
        }
    }
    
    // MARK: - Home
    public static var title: String {
        NSLocalizedString("home.title", bundle: .module, comment: "")
    }
    
    public static func greeting(_ name: String) -> String {
        String(format: NSLocalizedString("home.greeting", bundle: .module, comment: ""), name)
    }
    
    public static var rating: String {
        NSLocalizedString("home.rating", bundle: .module, comment: "")
    }
    
    // MARK: - Next Game
    public enum NextGame {
        public static var title: String {
            NSLocalizedString("home.nextGame.title", bundle: .module, comment: "")
        }
        public static var today: String {
            NSLocalizedString("home.nextGame.today", bundle: .module, comment: "")
        }
        public static var inProgress: String {
            NSLocalizedString("home.nextGame.inProgress", bundle: .module, comment: "")
        }
        public static var tomorrow: String {
            NSLocalizedString("home.nextGame.tomorrow", bundle: .module, comment: "")
        }
        public static var viewDetail: String {
            NSLocalizedString("home.nextGame.viewDetail", bundle: .module, comment: "")
        }
        public static var directions: String {
            NSLocalizedString("home.nextGame.directions", bundle: .module, comment: "")
        }
        public static var empty: String {
            NSLocalizedString("home.nextGame.empty", bundle: .module, comment: "")
        }
        public static var joinMatch: String {
            NSLocalizedString("home.nextGame.joinMatch", bundle: .module, comment: "")
        }
    }
    
    // MARK: - Suggested Games
    public enum SuggestedGames {
        public static var title: String {
            NSLocalizedString("home.suggestedGames.title", bundle: .module, comment: "")
        }
        public static var empty: String {
            NSLocalizedString("home.suggestedGames.empty", bundle: .module, comment: "")
        }
    }
    
    // MARK: - Stats
    public enum Stats {
        public static var title: String {
            NSLocalizedString("home.stats.title", bundle: .module, comment: "")
        }
        public static var played: String {
            NSLocalizedString("home.stats.played", bundle: .module, comment: "")
        }
        public static var won: String {
            NSLocalizedString("home.stats.won", bundle: .module, comment: "")
        }
        public static var mvp: String {
            NSLocalizedString("home.stats.mvp", bundle: .module, comment: "")
        }
    }

    // MARK: - Last Match
    public enum LastMatch {
        public static var title: String {
            NSLocalizedString("home.lastMatch.title", bundle: .module, comment: "")
        }
        public static var win: String {
            NSLocalizedString("home.lastMatch.win", bundle: .module, comment: "")
        }
        public static var loss: String {
            NSLocalizedString("home.lastMatch.loss", bundle: .module, comment: "")
        }
        public static var draw: String {
            NSLocalizedString("home.lastMatch.draw", bundle: .module, comment: "")
        }
        public static var completed: String {
            NSLocalizedString("home.lastMatch.completed", bundle: .module, comment: "")
        }
        public static func todayAt(_ time: String) -> String {
            String(format: NSLocalizedString("home.lastMatch.todayAt", bundle: .module, comment: ""), time)
        }
        public static func yesterdayAt(_ time: String) -> String {
            String(format: NSLocalizedString("home.lastMatch.yesterdayAt", bundle: .module, comment: ""), time)
        }
        public static func daysAgoAt(_ days: Int, _ time: String) -> String {
            String(format: NSLocalizedString("home.lastMatch.daysAgoAt", bundle: .module, comment: ""), days, time)
        }
        public static var empty: String {
            NSLocalizedString("home.lastMatch.empty", bundle: .module, comment: "")
        }
        public static var emptyAction: String {
            NSLocalizedString("home.lastMatch.emptyAction", bundle: .module, comment: "")
        }
    }
    
    // MARK: - Profile
    public enum Profile {
        public static var playerProfileTitle: String {
            NSLocalizedString("profile.playerProfileTitle", bundle: .module, comment: "")
        }
        public static var editProfile: String {
            NSLocalizedString("profile.editProfile", bundle: .module, comment: "")
        }
        public static var statistics: String {
            NSLocalizedString("profile.statistics", bundle: .module, comment: "")
        }
        public static var played: String {
            NSLocalizedString("profile.played", bundle: .module, comment: "")
        }
        public static var won: String {
            NSLocalizedString("profile.won", bundle: .module, comment: "")
        }
        public static var mvp: String {
            NSLocalizedString("profile.mvp", bundle: .module, comment: "")
        }
        public static var totalGoals: String {
            NSLocalizedString("profile.totalGoals", bundle: .module, comment: "")
        }
        public static var performance: String {
            NSLocalizedString("profile.performance", bundle: .module, comment: "")
        }
        public static var playerLevel: String {
            NSLocalizedString("profile.playerLevel", bundle: .module, comment: "")
        }
        public static var logoutTitle: String {
            NSLocalizedString("profile.logoutTitle", bundle: .module, comment: "")
        }
        public static var logoutMessage: String {
            NSLocalizedString("profile.logoutMessage", bundle: .module, comment: "")
        }
        public static var logoutConfirm: String {
            NSLocalizedString("profile.logoutConfirm", bundle: .module, comment: "")
        }
    }
    
    // MARK: - Matches List
    public enum Matches {
        public static var upcoming: String {
            NSLocalizedString("matches.upcoming", bundle: .module, comment: "")
        }
        public static var today: String {
            NSLocalizedString("matches.today", bundle: .module, comment: "")
        }
        public static var tomorrow: String {
            NSLocalizedString("matches.tomorrow", bundle: .module, comment: "")
        }
        public static var teamA: String {
            NSLocalizedString("matches.teamA", bundle: .module, comment: "")
        }
        public static var teamB: String {
            NSLocalizedString("matches.teamB", bundle: .module, comment: "")
        }
        public static func spotsLeft(_ count: Int) -> String {
            String(format: NSLocalizedString("matches.spotsLeft", bundle: .module, comment: ""), count)
        }
        public static var mixed: String {
            NSLocalizedString("matches.mixed", bundle: .module, comment: "")
        }
        public static var male: String {
            NSLocalizedString("matches.male", bundle: .module, comment: "")
        }
        public static var female: String {
            NSLocalizedString("matches.female", bundle: .module, comment: "")
        }
        public static var noLocation: String {
            NSLocalizedString("matches.noLocation", bundle: .module, comment: "")
        }
        public static var noMatchesAvailable: String {
            NSLocalizedString("matches.noMatchesAvailable", bundle: .module, comment: "")
        }
        public static var noMatchesSubtitle: String {
            NSLocalizedString("matches.noMatchesSubtitle", bundle: .module, comment: "")
        }
    }

    // MARK: - Common
    public enum Common {
        public static var retry: String {
            NSLocalizedString("common.retry", bundle: .module, comment: "")
        }
        public static var cancel: String {
            NSLocalizedString("common.cancel", bundle: .module, comment: "")
        }
        public static var ok: String {
            NSLocalizedString("common.ok", bundle: .module, comment: "")
        }
        public static var save: String {
            NSLocalizedString("common.save", bundle: .module, comment: "")
        }
        public static var copied: String {
            NSLocalizedString("common.copied", bundle: .module, comment: "")
        }
    }

    // MARK: - Match Status
    public enum MatchStatus {
        public static var scheduled: String {
            NSLocalizedString("matchStatus.scheduled", bundle: .module, comment: "")
        }
        public static var inProgress: String {
            NSLocalizedString("matchStatus.inProgress", bundle: .module, comment: "")
        }
        public static var pendingResult: String {
            NSLocalizedString("matchStatus.pendingResult", bundle: .module, comment: "")
        }
        public static var completed: String {
            NSLocalizedString("matchStatus.completed", bundle: .module, comment: "")
        }
        public static var canceled: String {
            NSLocalizedString("matchStatus.canceled", bundle: .module, comment: "")
        }
    }

    // MARK: - Reserved
    public enum Reserved {
        public static var title: String {
            NSLocalizedString("reserved.title", bundle: .module, comment: "")
        }
        public static var empty: String {
            NSLocalizedString("reserved.empty", bundle: .module, comment: "")
        }
        public static var emptySubtitle: String {
            NSLocalizedString("reserved.emptySubtitle", bundle: .module, comment: "")
        }
        public static var past: String {
            NSLocalizedString("reserved.past", bundle: .module, comment: "")
        }
        public static var tabUpcoming: String {
            NSLocalizedString("reserved.tab.upcoming", bundle: .module, comment: "")
        }
        public static var tabFinished: String {
            NSLocalizedString("reserved.tab.finished", bundle: .module, comment: "")
        }
        public static var tabCanceled: String {
            NSLocalizedString("reserved.tab.canceled", bundle: .module, comment: "")
        }
        public static var emptyUpcoming: String {
            NSLocalizedString("reserved.empty.upcoming", bundle: .module, comment: "")
        }
        public static var emptyFinished: String {
            NSLocalizedString("reserved.empty.finished", bundle: .module, comment: "")
        }
        public static var emptyCanceled: String {
            NSLocalizedString("reserved.empty.canceled", bundle: .module, comment: "")
        }
    }

    // MARK: - Match Detail
    public enum MatchDetail {
        /// Short label for WhatsApp guests saved with the automatic name.
        public static var guestShortName: String {
            NSLocalizedString("matchDetail.guestShortName", bundle: .module, comment: "")
        }
        public static var whatsappGuest: String {
            NSLocalizedString("matchDetail.whatsappGuest", bundle: .module, comment: "")
        }
        public static func organizedBy(_ name: String) -> String {
            String(format: NSLocalizedString("matchDetail.organizedBy", bundle: .module, comment: ""), name)
        }
        public static func winner(_ teamName: String) -> String {
            String(format: NSLocalizedString("matchDetail.winner", bundle: .module, comment: ""), teamName)
        }
        public static var draw: String {
            NSLocalizedString("matchDetail.draw", bundle: .module, comment: "")
        }
        public static var currentLineup: String {
            NSLocalizedString("matchDetail.currentLineup", bundle: .module, comment: "")
        }
        public static func playerCount(_ current: Int, _ max: Int) -> String {
            String(format: NSLocalizedString("matchDetail.playerCount", bundle: .module, comment: ""), current, max)
        }
        public static func spotsLeft(_ count: Int) -> String {
            String(format: NSLocalizedString("matchDetail.spotsLeft", bundle: .module, comment: ""), count)
        }
        public static var joinSlot: String {
            NSLocalizedString("matchDetail.joinSlot", bundle: .module, comment: "")
        }
        public static var reserved: String {
            NSLocalizedString("matchDetail.reserved", bundle: .module, comment: "")
        }
        public static var shareInvite: String {
            NSLocalizedString("matchDetail.share.invite", bundle: .module, comment: "")
        }
        public static func shareField(_ value: String) -> String {
            String(format: NSLocalizedString("matchDetail.share.field", bundle: .module, comment: ""), value)
        }
        public static func shareWhen(_ value: String) -> String {
            String(format: NSLocalizedString("matchDetail.share.when", bundle: .module, comment: ""), value)
        }
        public static func sharePrice(_ value: String) -> String {
            String(format: NSLocalizedString("matchDetail.share.price", bundle: .module, comment: ""), value)
        }
        public static func shareLocation(_ value: String) -> String {
            String(format: NSLocalizedString("matchDetail.share.location", bundle: .module, comment: ""), value)
        }
        public static var shareAccessibility: String {
            NSLocalizedString("matchDetail.share.accessibility", bundle: .module, comment: "")
        }
        public static var openLinkError: String {
            NSLocalizedString("matchDetail.share.openError", bundle: .module, comment: "")
        }
        public static var empty: String {
            NSLocalizedString("matchDetail.empty", bundle: .module, comment: "")
        }
        public static var fieldDetails: String {
            NSLocalizedString("matchDetail.fieldDetails", bundle: .module, comment: "")
        }
        public static var shoeType: String {
            NSLocalizedString("matchDetail.shoeType", bundle: .module, comment: "")
        }
        public static var fieldType: String {
            NSLocalizedString("matchDetail.fieldType", bundle: .module, comment: "")
        }
        /// Localized display names for the backend `fieldType` contract values.
        public enum FieldTypeValue {
            public static var artificialTurf: String {
                NSLocalizedString("matchDetail.fieldType.artificialTurf", bundle: .module, comment: "")
            }
            public static var naturalGrass: String {
                NSLocalizedString("matchDetail.fieldType.naturalGrass", bundle: .module, comment: "")
            }
            public static var indoor: String {
                NSLocalizedString("matchDetail.fieldType.indoor", bundle: .module, comment: "")
            }
            public static var futsal: String {
                NSLocalizedString("matchDetail.fieldType.futsal", bundle: .module, comment: "")
            }
        }
        /// Localized display names for the backend `footwearType` contract values.
        public enum FootwearValue {
            public static var turf: String {
                NSLocalizedString("matchDetail.footwear.turf", bundle: .module, comment: "")
            }
            public static var firmGround: String {
                NSLocalizedString("matchDetail.footwear.firmGround", bundle: .module, comment: "")
            }
            public static var artificialGrass: String {
                NSLocalizedString("matchDetail.footwear.artificialGrass", bundle: .module, comment: "")
            }
            public static var indoor: String {
                NSLocalizedString("matchDetail.footwear.indoor", bundle: .module, comment: "")
            }
            public static var rubber: String {
                NSLocalizedString("matchDetail.footwear.rubber", bundle: .module, comment: "")
            }
        }
        public static var parking: String {
            NSLocalizedString("matchDetail.parking", bundle: .module, comment: "")
        }
        public static var extraInfo: String {
            NSLocalizedString("matchDetail.extraInfo", bundle: .module, comment: "")
        }
        public static var yes: String {
            NSLocalizedString("matchDetail.yes", bundle: .module, comment: "")
        }
        public static var no: String {
            NSLocalizedString("matchDetail.no", bundle: .module, comment: "")
        }
        public static var rules: String {
            NSLocalizedString("matchDetail.rules", bundle: .module, comment: "")
        }
        public static var joinMatch: String {
            NSLocalizedString("matchDetail.joinMatch", bundle: .module, comment: "")
        }
        public static var joiningMatch: String {
            NSLocalizedString("matchDetail.joiningMatch", bundle: .module, comment: "")
        }
        public static var loadError: String {
            NSLocalizedString("matchDetail.loadError", bundle: .module, comment: "")
        }
        public static var joinError: String {
            NSLocalizedString("matchDetail.joinError", bundle: .module, comment: "")
        }
        public static var cancelMatch: String {
            NSLocalizedString("matchDetail.cancelMatch", bundle: .module, comment: "")
        }
        public static var cancelMatchConfirmTitle: String {
            NSLocalizedString("matchDetail.cancelMatchConfirmTitle", bundle: .module, comment: "")
        }
        public static var cancelMatchConfirm: String {
            NSLocalizedString("matchDetail.cancelMatchConfirm", bundle: .module, comment: "")
        }
        public static var cancelMatchConfirmMessage: String {
            NSLocalizedString("matchDetail.cancelMatchConfirmMessage", bundle: .module, comment: "")
        }
        public static var cancelMatchError: String {
            NSLocalizedString("matchDetail.cancelMatchError", bundle: .module, comment: "")
        }
        public static var leaveMatch: String {
            NSLocalizedString("matchDetail.leaveMatch", bundle: .module, comment: "")
        }
        public static var leaveMatchConfirmTitle: String {
            NSLocalizedString("matchDetail.leaveMatchConfirmTitle", bundle: .module, comment: "")
        }
        public static var leaveMatchConfirmMessage: String {
            NSLocalizedString("matchDetail.leaveMatchConfirmMessage", bundle: .module, comment: "")
        }
        public static var leaveMatchConfirm: String {
            NSLocalizedString("matchDetail.leaveMatchConfirm", bundle: .module, comment: "")
        }
        public static var leaveMatchError: String {
            NSLocalizedString("matchDetail.leaveMatchError", bundle: .module, comment: "")
        }
        public static func leaveNoRefundTitle(_ hours: Int) -> String {
            String(format: NSLocalizedString("matchDetail.leaveNoRefundTitle", bundle: .module, comment: ""), hours)
        }
        public static var leaveNoRefundMessage: String {
            NSLocalizedString("matchDetail.leaveNoRefundMessage", bundle: .module, comment: "")
        }
        public static var leaveNoRefundConfirm: String {
            NSLocalizedString("matchDetail.leaveNoRefundConfirm", bundle: .module, comment: "")
        }
        public static var leaveNoRefundCancel: String {
            NSLocalizedString("matchDetail.leaveNoRefundCancel", bundle: .module, comment: "")
        }
        public static var leaveSuccessTitle: String {
            NSLocalizedString("matchDetail.leaveSuccessTitle", bundle: .module, comment: "")
        }
        public static var leaveSuccessMessage: String {
            NSLocalizedString("matchDetail.leaveSuccessMessage", bundle: .module, comment: "")
        }
        public static var leaveSuccessUnderstood: String {
            NSLocalizedString("matchDetail.leaveSuccessUnderstood", bundle: .module, comment: "")
        }
        public static var reservationExpiredTitle: String {
            NSLocalizedString("matchDetail.reservationExpiredTitle", bundle: .module, comment: "")
        }
        public static var reservationExpiredMessage: String {
            NSLocalizedString("matchDetail.reservationExpiredMessage", bundle: .module, comment: "")
        }
        public static func joinOpensCountdown(_ time: String) -> String {
            String(format: NSLocalizedString("matchDetail.joinOpensCountdown", bundle: .module, comment: ""), time)
        }
        public static var joinNotOpenMessage: String {
            NSLocalizedString("matchDetail.joinNotOpenMessage", bundle: .module, comment: "")
        }
        public static var openInMapsTitle: String {
            NSLocalizedString("matchDetail.openInMapsTitle", bundle: .module, comment: "")
        }
        public static var openAppleMaps: String {
            NSLocalizedString("matchDetail.openAppleMaps", bundle: .module, comment: "")
        }
        public static var openGoogleMaps: String {
            NSLocalizedString("matchDetail.openGoogleMaps", bundle: .module, comment: "")
        }
        public static var playersLoadError: String {
            NSLocalizedString("matchDetail.playersLoadError", bundle: .module, comment: "")
        }
        public static var paymentReusedNotice: String {
            NSLocalizedString("matchDetail.paymentReusedNotice", bundle: .module, comment: "")
        }
        public static var goalsSummaryTitle: String {
            NSLocalizedString("matchDetail.goalsSummaryTitle", bundle: .module, comment: "")
        }
        public static var goalsSummarySubtitle: String {
            NSLocalizedString("matchDetail.goalsSummarySubtitle", bundle: .module, comment: "")
        }
        public static var bestPlayer: String {
            NSLocalizedString("matchDetail.bestPlayer", bundle: .module, comment: "")
        }
        public static var externalGoals: String {
            NSLocalizedString("matchDetail.externalGoals", bundle: .module, comment: "")
        }
    }

    // MARK: - Settings
    public enum Settings {
        public static var title: String {
            NSLocalizedString("settings.title", bundle: .module, comment: "")
        }
        public static var paymentMethods: String {
            NSLocalizedString("settings.paymentMethods", bundle: .module, comment: "")
        }
        public static var paymentMethodsDesc: String {
            NSLocalizedString("settings.paymentMethodsDesc", bundle: .module, comment: "")
        }
        public static var loadingPaymentMethods: String {
            NSLocalizedString("settings.loadingPaymentMethods", bundle: .module, comment: "")
        }
        public static var paymentMethodsOpenError: String {
            NSLocalizedString("settings.paymentMethodsOpenError", bundle: .module, comment: "")
        }
        public static var paymentHistory: String {
            NSLocalizedString("settings.paymentHistory", bundle: .module, comment: "")
        }
        public static var paymentHistoryDesc: String {
            NSLocalizedString("settings.paymentHistoryDesc", bundle: .module, comment: "")
        }
        public static var paymentSecurity: String {
            NSLocalizedString("settings.paymentSecurity", bundle: .module, comment: "")
        }
        public static var paymentSecurityDesc: String {
            NSLocalizedString("settings.paymentSecurityDesc", bundle: .module, comment: "")
        }
        public static var paymentSecurityBiometricReason: String {
            NSLocalizedString("settings.paymentSecurityBiometricReason", bundle: .module, comment: "")
        }
        public static var paymentSecurityBiometricFailedError: String {
            NSLocalizedString("settings.paymentSecurityBiometricFailedError", bundle: .module, comment: "")
        }
        public static var matchInvites: String {
            NSLocalizedString("settings.matchInvites", bundle: .module, comment: "")
        }
        public static var matchInvitesDesc: String {
            NSLocalizedString("settings.matchInvitesDesc", bundle: .module, comment: "")
        }
        public static var matchInvitesUpdateError: String {
            NSLocalizedString("settings.matchInvitesUpdateError", bundle: .module, comment: "")
        }
        public static var help: String {
            NSLocalizedString("settings.help", bundle: .module, comment: "")
        }
        public static var helpDesc: String {
            NSLocalizedString("settings.helpDesc", bundle: .module, comment: "")
        }
        public static var terms: String {
            NSLocalizedString("settings.terms", bundle: .module, comment: "")
        }
        public static var termsDesc: String {
            NSLocalizedString("settings.termsDesc", bundle: .module, comment: "")
        }
        public static var privacy: String {
            NSLocalizedString("settings.privacy", bundle: .module, comment: "")
        }
        public static var privacyDesc: String {
            NSLocalizedString("settings.privacyDesc", bundle: .module, comment: "")
        }
        public static var theme: String {
            NSLocalizedString("settings.theme", bundle: .module, comment: "")
        }
        public static var themeDesc: String {
            NSLocalizedString("settings.themeDesc", bundle: .module, comment: "")
        }
        public static var language: String {
            NSLocalizedString("settings.language", bundle: .module, comment: "")
        }
        public static var languageDesc: String {
            NSLocalizedString("settings.languageDesc", bundle: .module, comment: "")
        }
        public static var logout: String {
            NSLocalizedString("settings.logout", bundle: .module, comment: "")
        }
        public static var deleteAccount: String {
            NSLocalizedString("settings.deleteAccount", bundle: .module, comment: "")
        }
        public static var deleteAccountDesc: String {
            NSLocalizedString("settings.deleteAccountDesc", bundle: .module, comment: "")
        }
        public static var version: String {
            NSLocalizedString("settings.version", bundle: .module, comment: "")
        }
    }

    // MARK: - Delete Account
    public enum DeleteAccount {
        public static var dialogTitle: String {
            NSLocalizedString("deleteAccount.dialogTitle", bundle: .module, comment: "")
        }
        /// Warning copy for the confirmation dialog. `phrase` is the exact text the
        /// user must type (see `confirmationPhrase`).
        public static func dialogMessage(_ phrase: String) -> String {
            String(format: NSLocalizedString("deleteAccount.dialogMessage", bundle: .module, comment: ""), phrase)
        }
        /// Label for the confirmation text field.
        public static var confirmationLabel: String {
            NSLocalizedString("deleteAccount.confirmationLabel", bundle: .module, comment: "")
        }
        /// Localized phrase the user must type to enable the delete action. Shown in
        /// the dialog and matched locally (case-insensitively, trimmed).
        public static var confirmationPhrase: String {
            NSLocalizedString("deleteAccount.confirmationPhrase", bundle: .module, comment: "")
        }
        public static var confirmButton: String {
            NSLocalizedString("deleteAccount.confirmButton", bundle: .module, comment: "")
        }
        public static var successMessage: String {
            NSLocalizedString("deleteAccount.successMessage", bundle: .module, comment: "")
        }
        public static var genericError: String {
            NSLocalizedString("deleteAccount.genericError", bundle: .module, comment: "")
        }
        /// Shown when the typed phrase doesn't match `confirmationPhrase`.
        public static var phraseMismatchError: String {
            NSLocalizedString("deleteAccount.phraseMismatchError", bundle: .module, comment: "")
        }
        /// `LAContext` prompt shown before the confirmation dialog opens.
        public static var biometricReason: String {
            NSLocalizedString("deleteAccount.biometricReason", bundle: .module, comment: "")
        }
        /// Shown when biometric / passcode verification fails or is cancelled.
        public static var biometricFailedError: String {
            NSLocalizedString("deleteAccount.biometricFailedError", bundle: .module, comment: "")
        }
    }

    // MARK: - Edit Profile
    public enum EditProfile {
        public static var title: String {
            NSLocalizedString("editProfile.title", bundle: .module, comment: "")
        }
        public static var description: String {
            NSLocalizedString("editProfile.description", bundle: .module, comment: "")
        }
        public static var editAvatar: String {
            NSLocalizedString("editProfile.editAvatar", bundle: .module, comment: "")
        }
        public static var name: String {
            NSLocalizedString("editProfile.name", bundle: .module, comment: "")
        }
        public static var email: String {
            NSLocalizedString("editProfile.email", bundle: .module, comment: "")
        }
        public static var country: String {
            NSLocalizedString("editProfile.country", bundle: .module, comment: "")
        }
        public static var gender: String {
            NSLocalizedString("editProfile.gender", bundle: .module, comment: "")
        }
        public static var mainPosition: String {
            NSLocalizedString("editProfile.mainPosition", bundle: .module, comment: "")
        }
        public static var takePhoto: String {
            NSLocalizedString("editProfile.takePhoto", bundle: .module, comment: "")
        }
        public static var chooseFromGallery: String {
            NSLocalizedString("editProfile.chooseFromGallery", bundle: .module, comment: "")
        }
        public static var cancel: String {
            NSLocalizedString("editProfile.cancel", bundle: .module, comment: "")
        }
        public static var avatarPickerTitle: String {
            NSLocalizedString("editProfile.avatarPickerTitle", bundle: .module, comment: "")
        }
        public static var avatarPickerSubtitle: String {
            NSLocalizedString("editProfile.avatarPickerSubtitle", bundle: .module, comment: "")
        }
        public static var takePhotoSubtitle: String {
            NSLocalizedString("editProfile.takePhotoSubtitle", bundle: .module, comment: "")
        }
        public static var gallerySubtitle: String {
            NSLocalizedString("editProfile.gallerySubtitle", bundle: .module, comment: "")
        }
        public static var confirmImageTitle: String {
            NSLocalizedString("editProfile.confirmImageTitle", bundle: .module, comment: "")
        }
        public static var confirmImageMessage: String {
            NSLocalizedString("editProfile.confirmImageMessage", bundle: .module, comment: "")
        }
        public static var cropHint: String {
            NSLocalizedString("editProfile.cropHint", bundle: .module, comment: "")
        }
        public static var useImage: String {
            NSLocalizedString("editProfile.useImage", bundle: .module, comment: "")
        }
        public static var uploadError: String {
            NSLocalizedString("editProfile.uploadError", bundle: .module, comment: "")
        }
        public static var uploadSuccess: String {
            NSLocalizedString("editProfile.uploadSuccess", bundle: .module, comment: "")
        }
        public static var editName: String {
            NSLocalizedString("editProfile.editName", bundle: .module, comment: "")
        }
        public static var editNameDesc: String {
            NSLocalizedString("editProfile.editNameDesc", bundle: .module, comment: "")
        }
        public static var firstName: String {
            NSLocalizedString("editProfile.firstName", bundle: .module, comment: "")
        }
        public static var lastName: String {
            NSLocalizedString("editProfile.lastName", bundle: .module, comment: "")
        }
        public static var editCountry: String {
            NSLocalizedString("editProfile.editCountry", bundle: .module, comment: "")
        }
        public static var editCountryDesc: String {
            NSLocalizedString("editProfile.editCountryDesc", bundle: .module, comment: "")
        }
        public static var searchCountry: String {
            NSLocalizedString("editProfile.searchCountry", bundle: .module, comment: "")
        }
        public static var editGender: String {
            NSLocalizedString("editProfile.editGender", bundle: .module, comment: "")
        }
        public static var editGenderDesc: String {
            NSLocalizedString("editProfile.editGenderDesc", bundle: .module, comment: "")
        }
        public static var editPosition: String {
            NSLocalizedString("editProfile.editPosition", bundle: .module, comment: "")
        }
        public static var editPositionDesc: String {
            NSLocalizedString("editProfile.editPositionDesc", bundle: .module, comment: "")
        }
    }

    // MARK: - Join Alert
    public enum JoinAlert {
        public static var title: String {
            NSLocalizedString("matchDetail.join.alert.title", bundle: .module, comment: "")
        }
        public static var message: String {
            NSLocalizedString("matchDetail.join.alert.message", bundle: .module, comment: "")
        }
        public static var payNow: String {
            NSLocalizedString("matchDetail.join.alert.payNow", bundle: .module, comment: "")
        }
        public static var payLater: String {
            NSLocalizedString("matchDetail.join.alert.payLater", bundle: .module, comment: "")
        }
        public static func countdown(_ time: String) -> String {
            String(format: NSLocalizedString("matchDetail.join.alert.countdown", bundle: .module, comment: ""), time)
        }
        public static var pay: String {
            NSLocalizedString("matchDetail.join.alert.pay", bundle: .module, comment: "")
        }
    }

    // MARK: - Payment Info (when the real charge happens)
    public enum PaymentInfo {
        private static func text(_ key: String) -> String {
            NSLocalizedString(key, bundle: .module, comment: "")
        }
        public static var holdTitle: String { text("paymentInfo.holdTitle") }
        public static var holdMessage: String { text("paymentInfo.holdMessage") }
        public static func chargeTitle(_ hours: Int) -> String {
            String(format: text("paymentInfo.chargeTitle"), hours)
        }
        public static func chargeMessage(_ hours: Int, _ date: String) -> String {
            String(format: text("paymentInfo.chargeMessage"), hours, date)
        }
        public static func chargeMessageImmediate(_ hours: Int) -> String {
            String(format: text("paymentInfo.chargeMessageImmediate"), hours)
        }
        public static var noRefundTitle: String { text("paymentInfo.noRefundTitle") }
        public static func noRefundMessage(_ hours: Int) -> String {
            String(format: text("paymentInfo.noRefundMessage"), hours)
        }
        public static var next: String { text("paymentInfo.next") }
        public static var understood: String { text("paymentInfo.understood") }
        public static var close: String { text("paymentInfo.close") }
        public static var infoButton: String { text("paymentInfo.infoButton") }
    }

    // MARK: - Error Overlay
    public enum ErrorOverlay {
        public static var title: String {
            NSLocalizedString("error.overlay.title", bundle: .module, comment: "")
        }
        public static var message: String {
            NSLocalizedString("error.overlay.message", bundle: .module, comment: "")
        }
        public static var understood: String {
            NSLocalizedString("error.overlay.understood", bundle: .module, comment: "")
        }
        /// Generic message for the full-screen error state (no cache + load failed).
        public static var fullScreenMessage: String {
            NSLocalizedString("error.fullScreen.message", bundle: .module, comment: "")
        }
        /// Toast message when a refresh fails but cached content is still shown.
        public static var refreshMessage: String {
            NSLocalizedString("error.refresh.message", bundle: .module, comment: "")
        }
    }

    // MARK: - Payment
    public enum Payment {
        public static var errorTitle: String {
            NSLocalizedString("payment.errorTitle", bundle: .module, comment: "")
        }
        public static var successTitle: String {
            NSLocalizedString("payment.successTitle", bundle: .module, comment: "")
        }
        public static var successMessage: String {
            NSLocalizedString("payment.successMessage", bundle: .module, comment: "")
        }
        public static var understood: String {
            NSLocalizedString("payment.understood", bundle: .module, comment: "")
        }
        /// `LAContext` prompt shown before the Stripe payment sheet is presented.
        public static var biometricReason: String {
            NSLocalizedString("payment.biometricReason", bundle: .module, comment: "")
        }
        public static var confirmationError: String {
            NSLocalizedString("payment.confirmationError", bundle: .module, comment: "")
        }
        public static var confirming: String {
            NSLocalizedString("payment.confirming", bundle: .module, comment: "")
        }
    }

    // MARK: - Payment History
    public enum PaymentHistory {
        public static var title: String {
            NSLocalizedString("paymentHistory.title", bundle: .module, comment: "")
        }
        public static var sectionTitle: String {
            NSLocalizedString("paymentHistory.sectionTitle", bundle: .module, comment: "")
        }
        public static var empty: String {
            NSLocalizedString("paymentHistory.empty", bundle: .module, comment: "")
        }
        public static var card: String {
            NSLocalizedString("paymentHistory.card", bundle: .module, comment: "")
        }
        public static var columnDate: String {
            NSLocalizedString("paymentHistory.columnDate", bundle: .module, comment: "")
        }
        public static var columnAmount: String {
            NSLocalizedString("paymentHistory.columnAmount", bundle: .module, comment: "")
        }
        public static var columnStatus: String {
            NSLocalizedString("paymentHistory.columnStatus", bundle: .module, comment: "")
        }
        public static var columnTransactionId: String {
            NSLocalizedString("paymentHistory.columnTransactionId", bundle: .module, comment: "")
        }
        public static var columnCard: String {
            NSLocalizedString("paymentHistory.columnCard", bundle: .module, comment: "")
        }
        public static var statusSuccess: String {
            NSLocalizedString("paymentHistory.statusSuccess", bundle: .module, comment: "")
        }
        public static var statusFailed: String {
            NSLocalizedString("paymentHistory.statusFailed", bundle: .module, comment: "")
        }
        public static var statusCanceled: String {
            NSLocalizedString("paymentHistory.statusCanceled", bundle: .module, comment: "")
        }
        public static var statusPending: String {
            NSLocalizedString("paymentHistory.statusPending", bundle: .module, comment: "")
        }
        public static var statusRefunded: String {
            NSLocalizedString("paymentHistory.statusRefunded", bundle: .module, comment: "")
        }
    }

    // MARK: - Pending Payment (recovery when local cache is missing)
    public enum PendingPayment {
        public static var notRecoverableTitle: String {
            NSLocalizedString("matchDetail.pendingPayment.notRecoverableTitle", bundle: .module, comment: "")
        }
        public static var notRecoverableDefaultMessage: String {
            NSLocalizedString("matchDetail.pendingPayment.notRecoverableDefaultMessage", bundle: .module, comment: "")
        }
        public static var retryLaterTitle: String {
            NSLocalizedString("matchDetail.pendingPayment.retryLaterTitle", bundle: .module, comment: "")
        }
        public static var retryLaterDefaultMessage: String {
            NSLocalizedString("matchDetail.pendingPayment.retryLaterDefaultMessage", bundle: .module, comment: "")
        }
    }

    // MARK: - Guest (browsing without an account)
    public enum Guest {
        public static var signIn: String {
            NSLocalizedString("guest.signIn", bundle: .module, comment: "")
        }
        public static var browseMatches: String {
            NSLocalizedString("guest.browseMatches", bundle: .module, comment: "")
        }
        public static var homeTitle: String {
            NSLocalizedString("guest.home.title", bundle: .module, comment: "")
        }
        public static var homeMessage: String {
            NSLocalizedString("guest.home.message", bundle: .module, comment: "")
        }
        public static var reservedTitle: String {
            NSLocalizedString("guest.reserved.title", bundle: .module, comment: "")
        }
        public static var reservedMessage: String {
            NSLocalizedString("guest.reserved.message", bundle: .module, comment: "")
        }
        public static var profileTitle: String {
            NSLocalizedString("guest.profile.title", bundle: .module, comment: "")
        }
        public static var profileMessage: String {
            NSLocalizedString("guest.profile.message", bundle: .module, comment: "")
        }
        public static var lineupTitle: String {
            NSLocalizedString("guest.lineup.title", bundle: .module, comment: "")
        }
        public static var lineupMessage: String {
            NSLocalizedString("guest.lineup.message", bundle: .module, comment: "")
        }
    }

    // MARK: - Home Ranking card
    public enum HomeRanking {
        private static func text(_ key: String) -> String {
            NSLocalizedString(key, bundle: .module, comment: "")
        }
        public static var sectionTitle: String { text("home.ranking.sectionTitle") }
        public static var cardTitle: String { text("home.ranking.cardTitle") }
        public static func position(_ position: Int) -> String {
            String(format: text("home.ranking.position"), position)
        }
        public static var yourPlace: String { text("home.ranking.yourPlace") }
        public static var global: String { text("home.ranking.global") }
        /// "7 wins · 12 matches played", each part pluralized.
        public static func statistics(victories: Int, matchesPlayed: Int) -> String {
            String(
                format: text("home.ranking.statistics"),
                victoriesCount(victories),
                String.localizedStringWithFormat(text("home.ranking.matches"), matchesPlayed)
            )
        }
        /// "1 win away from tying #4": the goal is to tie, never a promise to pass.
        public static func nextTarget(victories: Int, position: Int) -> String {
            String(format: text("home.ranking.nextTarget"), victoriesCount(victories), position)
        }
        public static func victoriesCount(_ count: Int) -> String {
            String.localizedStringWithFormat(text("home.ranking.victories"), count)
        }
        public static var emptyTitle: String { text("home.ranking.emptyTitle") }
        public static var emptyDescription: String { text("home.ranking.emptyDescription") }
        public static var unavailable: String { text("home.ranking.unavailable") }
        public static var retryHint: String { text("home.ranking.retryHint") }
        public static var viewClassification: String { text("home.ranking.viewClassification") }
    }

    // MARK: - Ranking screen
    public enum Ranking {
        private static func text(_ key: String) -> String {
            NSLocalizedString(key, bundle: .module, comment: "")
        }
        public static var title: String { text("ranking.title") }
        public static var headline: String { text("ranking.headline") }
        public static var globalSubtitle: String { text("ranking.globalSubtitle") }
        public static func communitySubtitle(_ name: String) -> String {
            String(format: text("ranking.communitySubtitle"), name)
        }
        public static var monthlySeason: String { text("ranking.monthlySeason") }
        public static var currentSeason: String { text("ranking.currentSeason") }
        public static var selectSeason: String { text("ranking.selectSeason") }
        public static var victoriesTab: String { text("ranking.victoriesTab") }
        public static var goalsTab: String { text("ranking.goalsTab") }
        public static var goalsColumn: String { text("ranking.goalsColumn") }
        /// Unit under a podium score: "win"/"wins", "goal"/"goals".
        public static func victoryUnit(_ count: Int) -> String {
            text(count == 1 ? "ranking.unit.victory.one" : "ranking.unit.victory.other")
        }
        public static func goalUnit(_ count: Int) -> String {
            text(count == 1 ? "ranking.unit.goal.one" : "ranking.unit.goal.other")
        }
        public static func scoreAccessibility(_ count: Int, unit: String) -> String {
            String(format: text("ranking.scoreAccessibility"), count, unit)
        }
        public static var classificationTitle: String { text("ranking.classificationTitle") }
        public static var positionColumn: String { text("ranking.positionColumn") }
        public static var playerColumn: String { text("ranking.playerColumn") }
        public static var matchesColumn: String { text("ranking.matchesColumn") }
        public static func place(_ position: Int) -> String {
            String(format: text("ranking.place"), position)
        }
        public static var you: String { text("ranking.you") }
        public static var playerFallback: String { text("ranking.playerFallback") }
        public static var yourPosition: String { text("ranking.yourPosition") }
        public static var loadMore: String { text("ranking.loadMore") }
        public static var retry: String { text("ranking.retry") }
        public static var loadFailed: String { text("ranking.loadFailed") }
        public static var refreshFailed: String { text("ranking.refreshFailed") }
        public static var emptyTitle: String { text("ranking.emptyTitle") }
        public static var emptyDescription: String { text("ranking.emptyDescription") }
        public static var joinTitle: String { text("ranking.joinTitle") }
        public static var notParticipating: String { text("ranking.notParticipating") }
        public static var aboutTitle: String { text("ranking.aboutTitle") }
        public static var aboutSummary: String { text("ranking.aboutSummary") }
        public static var aboutExpanded: String { text("ranking.aboutExpanded") }
        public static var aboutCollapsed: String { text("ranking.aboutCollapsed") }
        public static var matchesExplained: String { text("ranking.matchesExplained") }
        public static var resultsNote: String { text("ranking.resultsNote") }
        public static var tiesNote: String { text("ranking.tiesNote") }
        public static func timeZoneNote(deviceZone: String, seasonZone: String) -> String {
            String(format: text("ranking.timeZoneNote"), deviceZone, seasonZone)
        }
        public static func updatedAt(_ date: String) -> String {
            String(format: text("ranking.updatedAt"), date)
        }
    }
}
