import Foundation

// MARK: - AdminFeature Localization

enum L10n {
    enum Common {
        static var cancel: String {
            NSLocalizedString("common.cancel", bundle: .module, comment: "")
        }
        static var errorTitle: String {
            NSLocalizedString("common.errorTitle", bundle: .module, comment: "")
        }
        static var retry: String {
            NSLocalizedString("common.retry", bundle: .module, comment: "")
        }
        static var ok: String {
            NSLocalizedString("common.ok", bundle: .module, comment: "")
        }
    }
    enum Admin {
        enum ActionCard {
            static var newMatch: String {
                NSLocalizedString("admin.actionCard.newMatch", bundle: .module, comment: "")
            }
            static var newField: String {
                NSLocalizedString("admin.actionCard.newField", bundle: .module, comment: "")
            }
            static var newLocation: String {
                NSLocalizedString("admin.actionCard.newLocation", bundle: .module, comment: "")
            }

            enum Title {
                static var newMatch: String {
                    NSLocalizedString("admin.actionCard.newMatch.title", bundle: .module, comment: "")
                }
                static var newField: String {
                    NSLocalizedString("admin.actionCard.newField.title", bundle: .module, comment: "")
                }
                static var newLocation: String {
                    NSLocalizedString("admin.actionCard.newLocation.title", bundle: .module, comment: "")
                }
            }
        }

        enum Panel {
            static var title: String {
                NSLocalizedString("admin.panel.title", bundle: .module, comment: "")
            }
            static func greeting(_ name: String) -> String {
                String(format: NSLocalizedString("admin.panel.greeting", bundle: .module, comment: ""), name)
            }
        }

        enum Stats {
            static var upcomingMatches: String {
                NSLocalizedString("admin.stats.upcomingMatches", bundle: .module, comment: "")
            }
            static var registeredFields: String {
                NSLocalizedString("admin.stats.registeredFields", bundle: .module, comment: "")
            }
            static var registeredLocations: String {
                NSLocalizedString("admin.stats.registeredLocations", bundle: .module, comment: "")
            }
        }

        enum UpcomingMatches {
            static var title: String {
                NSLocalizedString("admin.upcomingMatches.title", bundle: .module, comment: "")
            }
            static var viewAll: String {
                NSLocalizedString("admin.upcomingMatches.viewAll", bundle: .module, comment: "")
            }
        }
    }

    enum NewField {
        static var title: String {
            NSLocalizedString("newField.title", bundle: .module, comment: "")
        }
        static var save: String {
            NSLocalizedString("newField.save", bundle: .module, comment: "")
        }
        static var fieldName: String {
            NSLocalizedString("newField.fieldName", bundle: .module, comment: "")
        }
        static var capacity: String {
            NSLocalizedString("newField.capacity", bundle: .module, comment: "")
        }
        static var price: String {
            NSLocalizedString("newField.price", bundle: .module, comment: "")
        }
        static var parking: String {
            NSLocalizedString("newField.parking", bundle: .module, comment: "")
        }
        static var description: String {
            NSLocalizedString("newField.description", bundle: .module, comment: "")
        }
        static var extraInfo: String {
            NSLocalizedString("newField.extraInfo", bundle: .module, comment: "")
        }
        static var fieldTypeTitle: String {
            NSLocalizedString("newField.fieldTypeTitle", bundle: .module, comment: "")
        }
        static var footwearTypeTitle: String {
            NSLocalizedString("newField.footwearTypeTitle", bundle: .module, comment: "")
        }
    }

    enum NewLocation {
        static var title: String {
            NSLocalizedString("newLocation.title", bundle: .module, comment: "")
        }
        static var save: String {
            NSLocalizedString("newLocation.save", bundle: .module, comment: "")
        }
        static var selectCountryAndCity: String {
            NSLocalizedString("newLocation.selectCountryAndCity", bundle: .module, comment: "")
        }
        static var markLocation: String {
            NSLocalizedString("newLocation.markLocation", bundle: .module, comment: "")
        }
        static var searchAddress: String {
            NSLocalizedString("newLocation.searchAddress", bundle: .module, comment: "")
        }
        static var searchPlaceholder: String {
            NSLocalizedString("newLocation.searchPlaceholder", bundle: .module, comment: "")
        }
        static var searching: String {
            NSLocalizedString("newLocation.searching", bundle: .module, comment: "")
        }
        static var locationInfo: String {
            NSLocalizedString("newLocation.locationInfo", bundle: .module, comment: "")
        }
        static var address: String {
            NSLocalizedString("newLocation.address", bundle: .module, comment: "")
        }
        static var latitude: String {
            NSLocalizedString("newLocation.latitude", bundle: .module, comment: "")
        }
        static var longitude: String {
            NSLocalizedString("newLocation.longitude", bundle: .module, comment: "")
        }
        static var addressNotInCity: String {
            NSLocalizedString("newLocation.addressNotInCity", bundle: .module, comment: "")
        }
    }

    enum NewMatch {
        static var title: String {
            NSLocalizedString("newMatch.title", bundle: .module, comment: "")
        }
        static var save: String {
            NSLocalizedString("newMatch.save", bundle: .module, comment: "")
        }
        static var saved: String {
            NSLocalizedString("newMatch.saved", bundle: .module, comment: "")
        }

        enum Publish {
            static var title: String {
                NSLocalizedString("newMatch.publish.title", bundle: .module, comment: "")
            }
            static var message: String {
                NSLocalizedString("newMatch.publish.message", bundle: .module, comment: "")
            }
            static var confirm: String {
                NSLocalizedString("newMatch.publish.confirm", bundle: .module, comment: "")
            }
        }

        enum Players {
            static var min: String {
                NSLocalizedString("newMatch.players.min", bundle: .module, comment: "")
            }
            static var max: String {
                NSLocalizedString("newMatch.players.max", bundle: .module, comment: "")
            }
            static func fieldMax(_ count: Int) -> String {
                String(format: NSLocalizedString("newMatch.players.fieldMax", bundle: .module, comment: ""), count)
            }
            static func exceedsFieldMax(_ count: Int) -> String {
                String(format: NSLocalizedString("newMatch.players.exceedsFieldMax", bundle: .module, comment: ""), count)
            }
        }

        enum Section {
            enum Location {
                static var title: String {
                    NSLocalizedString("newMatch.section.location", bundle: .module, comment: "")
                }
                static var description: String {
                    NSLocalizedString("newMatch.section.location.description", bundle: .module, comment: "")
                }
            }
            enum DateTime {
                static var title: String {
                    NSLocalizedString("newMatch.section.datetime", bundle: .module, comment: "")
                }
                static var description: String {
                    NSLocalizedString("newMatch.section.datetime.description", bundle: .module, comment: "")
                }
            }
            enum Players {
                static var title: String {
                    NSLocalizedString("newMatch.section.players", bundle: .module, comment: "")
                }
                static var description: String {
                    NSLocalizedString("newMatch.section.players.description", bundle: .module, comment: "")
                }
            }
            enum Cost {
                static var title: String {
                    NSLocalizedString("newMatch.section.cost", bundle: .module, comment: "")
                }
                static var description: String {
                    NSLocalizedString("newMatch.section.cost.description", bundle: .module, comment: "")
                }
            }
            enum Organizer {
                static var title: String {
                    NSLocalizedString("newMatch.section.organizer", bundle: .module, comment: "")
                }
                static var description: String {
                    NSLocalizedString("newMatch.section.organizer.description", bundle: .module, comment: "")
                }
            }
            enum Teams {
                static var title: String {
                    NSLocalizedString("newMatch.section.teams", bundle: .module, comment: "")
                }
                static var description: String {
                    NSLocalizedString("newMatch.section.teams.description", bundle: .module, comment: "")
                }
            }
            enum Gender {
                static var title: String {
                    NSLocalizedString("newMatch.section.gender", bundle: .module, comment: "")
                }
                static var description: String {
                    NSLocalizedString("newMatch.section.gender.description", bundle: .module, comment: "")
                }
            }
            enum Level {
                static var title: String {
                    NSLocalizedString("newMatch.section.level", bundle: .module, comment: "")
                }
                static var description: String {
                    NSLocalizedString("newMatch.section.level.description", bundle: .module, comment: "")
                }
            }
        }

        static var fieldLabel: String {
            NSLocalizedString("newMatch.field.label", bundle: .module, comment: "")
        }
        static var dateLabel: String {
            NSLocalizedString("newMatch.date.label", bundle: .module, comment: "")
        }
        static var startTimeLabel: String {
            NSLocalizedString("newMatch.time.start", bundle: .module, comment: "")
        }
        static var endTimeLabel: String {
            NSLocalizedString("newMatch.time.end", bundle: .module, comment: "")
        }
        static var timePlaceholder: String {
            NSLocalizedString("newMatch.time.placeholder", bundle: .module, comment: "")
        }
        static var timeDone: String {
            NSLocalizedString("newMatch.time.done", bundle: .module, comment: "")
        }

        enum Date {
            static var pastError: String {
                NSLocalizedString("newMatch.date.pastError", bundle: .module, comment: "")
            }
        }
        static var priceLabel: String {
            NSLocalizedString("newMatch.price.label", bundle: .module, comment: "")
        }
        static var organizerLabel: String {
            NSLocalizedString("newMatch.organizer.label", bundle: .module, comment: "")
        }
        static var genderLabel: String {
            NSLocalizedString("newMatch.gender.label", bundle: .module, comment: "")
        }
        static var levelLabel: String {
            NSLocalizedString("newMatch.level.label", bundle: .module, comment: "")
        }
        static var loadingFields: String {
            NSLocalizedString("newMatch.loadingFields", bundle: .module, comment: "")
        }
        static var teamALabel: String {
            NSLocalizedString("newMatch.teamA.label", bundle: .module, comment: "")
        }
        static var teamBLabel: String {
            NSLocalizedString("newMatch.teamB.label", bundle: .module, comment: "")
        }
        static var loadingTeams: String {
            NSLocalizedString("newMatch.loadingTeams", bundle: .module, comment: "")
        }
        static var loadingOrganizers: String {
            NSLocalizedString("newMatch.loadingOrganizers", bundle: .module, comment: "")
        }
    }

    enum Pricing {
        static var title: String {
            NSLocalizedString("pricing.title", bundle: .module, comment: "")
        }
        static var confirm: String {
            NSLocalizedString("pricing.confirm", bundle: .module, comment: "")
        }
        static var change: String {
            NSLocalizedString("pricing.change", bundle: .module, comment: "")
        }
        static var notSelected: String {
            NSLocalizedString("pricing.notSelected", bundle: .module, comment: "")
        }
        static var selectPrice: String {
            NSLocalizedString("pricing.selectPrice", bundle: .module, comment: "")
        }
        static var minToStart: String {
            NSLocalizedString("pricing.minToStart", bundle: .module, comment: "")
        }
        static var breakEven: String {
            NSLocalizedString("pricing.breakEven", bundle: .module, comment: "")
        }
        static var profitMin: String {
            NSLocalizedString("pricing.profitMin", bundle: .module, comment: "")
        }
        static var profitFull: String {
            NSLocalizedString("pricing.profitFull", bundle: .module, comment: "")
        }
        static func breakdownTitle(_ players: Int) -> String {
            String(format: NSLocalizedString("pricing.breakdownTitle", bundle: .module, comment: ""), players)
        }
        static var breakdownHint: String {
            NSLocalizedString("pricing.breakdownHint", bundle: .module, comment: "")
        }
        static var customHint: String {
            NSLocalizedString("pricing.customHint", bundle: .module, comment: "")
        }
        static var loading: String {
            NSLocalizedString("pricing.loading", bundle: .module, comment: "")
        }
        static var recalculating: String {
            NSLocalizedString("pricing.recalculating", bundle: .module, comment: "")
        }
        static var currentSelection: String {
            NSLocalizedString("pricing.currentSelection", bundle: .module, comment: "")
        }
        static var perPlayer: String {
            NSLocalizedString("pricing.perPlayer", bundle: .module, comment: "")
        }
        static var minToStartHint: String {
            NSLocalizedString("pricing.minToStartHint", bundle: .module, comment: "")
        }
        static var viable: String {
            NSLocalizedString("pricing.viable", bundle: .module, comment: "")
        }
        static var notViable: String {
            NSLocalizedString("pricing.notViable", bundle: .module, comment: "")
        }
        static var notViableHint: String {
            NSLocalizedString("pricing.notViableHint", bundle: .module, comment: "")
        }
        static var recommended: String {
            NSLocalizedString("pricing.recommended", bundle: .module, comment: "")
        }
        static var grossRevenue: String {
            NSLocalizedString("pricing.grossRevenue", bundle: .module, comment: "")
        }
        static var stripeFixed: String {
            NSLocalizedString("pricing.stripeFixed", bundle: .module, comment: "")
        }
        static var stripePct: String {
            NSLocalizedString("pricing.stripePct", bundle: .module, comment: "")
        }
        static var totalStripe: String {
            NSLocalizedString("pricing.totalStripe", bundle: .module, comment: "")
        }
        static var netAfterStripe: String {
            NSLocalizedString("pricing.netAfterStripe", bundle: .module, comment: "")
        }
        static var fieldCost: String {
            NSLocalizedString("pricing.fieldCost", bundle: .module, comment: "")
        }
        static var organizerFee: String {
            NSLocalizedString("pricing.organizerFee", bundle: .module, comment: "")
        }
        static var estimatedProfit: String {
            NSLocalizedString("pricing.estimatedProfit", bundle: .module, comment: "")
        }
        static var pricePerPlayer: String? {
            NSLocalizedString("pricing.pricePerPlayer", bundle: .module, comment: "")
        }
    }

    enum Location {
        enum Delete {
            static var title: String {
                NSLocalizedString("location.delete.title", bundle: .module, comment: "")
            }
            static var message: String {
                NSLocalizedString("location.delete.message", bundle: .module, comment: "")
            }
            static var confirm: String {
                NSLocalizedString("location.delete.confirm", bundle: .module, comment: "")
            }
        }
    }

    enum Locations {
        static var title: String {
            NSLocalizedString("locations.title", bundle: .module, comment: "")
        }
    }

    enum Fields {
        static var title: String {
            NSLocalizedString("fields.title", bundle: .module, comment: "")
        }
        static var emptyList: String {
            NSLocalizedString("fields.emptyList", bundle: .module, comment: "")
        }
    }

    enum EditField {
        static var title: String {
            NSLocalizedString("editField.title", bundle: .module, comment: "")
        }
        static var save: String {
            NSLocalizedString("editField.save", bundle: .module, comment: "")
        }
        static func rule(_ number: Int) -> String {
            String(format: NSLocalizedString("editField.rule", bundle: .module, comment: ""), number)
        }
        static var addRule: String {
            NSLocalizedString("editField.addRule", bundle: .module, comment: "")
        }
    }

    enum EditLocation {
        static var title: String {
            NSLocalizedString("editLocation.title", bundle: .module, comment: "")
        }
    }

    enum AdminMatches {
        static var title: String {
            NSLocalizedString("adminMatches.title", bundle: .module, comment: "")
        }
        static var heading: String {
            NSLocalizedString("adminMatches.heading", bundle: .module, comment: "")
        }
        static var description: String {
            NSLocalizedString("adminMatches.description", bundle: .module, comment: "")
        }
        static var tabUpcoming: String {
            NSLocalizedString("adminMatches.tabUpcoming", bundle: .module, comment: "")
        }
        static var tabFinished: String {
            NSLocalizedString("adminMatches.tabFinished", bundle: .module, comment: "")
        }
        static var tabCanceled: String {
            NSLocalizedString("adminMatches.tabCanceled", bundle: .module, comment: "")
        }
        static var sectionToday: String {
            NSLocalizedString("adminMatches.sectionToday", bundle: .module, comment: "")
        }
        static var sectionTomorrow: String {
            NSLocalizedString("adminMatches.sectionTomorrow", bundle: .module, comment: "")
        }
        static var emptyAll: String {
            NSLocalizedString("adminMatches.emptyAll", bundle: .module, comment: "")
        }
        static var emptyUpcoming: String {
            NSLocalizedString("adminMatches.emptyUpcoming", bundle: .module, comment: "")
        }
        static var emptyFinished: String {
            NSLocalizedString("adminMatches.emptyFinished", bundle: .module, comment: "")
        }
        static var emptyCanceled: String {
            NSLocalizedString("adminMatches.emptyCanceled", bundle: .module, comment: "")
        }
        static var incomplete: String {
            NSLocalizedString("adminMatches.incomplete", bundle: .module, comment: "")
        }
    }

    enum AdminFields {
        static var heading: String {
            NSLocalizedString("adminFields.heading", bundle: .module, comment: "")
        }
        static var description: String {
            NSLocalizedString("adminFields.description", bundle: .module, comment: "")
        }
    }

    enum EditMatch {
        static var title: String {
            NSLocalizedString("editMatch.title", bundle: .module, comment: "")
        }
        static var saveChanges: String {
            NSLocalizedString("editMatch.saveChanges", bundle: .module, comment: "")
        }
        static var confirmTitle: String {
            NSLocalizedString("editMatch.confirmTitle", bundle: .module, comment: "")
        }
        static var confirmMessage: String {
            NSLocalizedString("editMatch.confirmMessage", bundle: .module, comment: "")
        }
        static var confirmButton: String {
            NSLocalizedString("editMatch.confirmButton", bundle: .module, comment: "")
        }
        static var successMessage: String {
            NSLocalizedString("editMatch.successMessage", bundle: .module, comment: "")
        }
    }

    enum CancelMatch {
        static var title: String {
            NSLocalizedString("cancelMatch.title", bundle: .module, comment: "")
        }
        static var noPayMessage: String {
            NSLocalizedString("cancelMatch.noPayMessage", bundle: .module, comment: "")
        }
        static var withPayMessage: String {
            NSLocalizedString("cancelMatch.withPayMessage", bundle: .module, comment: "")
        }
        static var confirmButton: String {
            NSLocalizedString("cancelMatch.confirmButton", bundle: .module, comment: "")
        }
        static var backButton: String {
            NSLocalizedString("cancelMatch.backButton", bundle: .module, comment: "")
        }
        static var reasonTitle: String {
            NSLocalizedString("cancelMatch.reasonTitle", bundle: .module, comment: "")
        }
        static var reasonSubtitle: String {
            NSLocalizedString("cancelMatch.reasonSubtitle", bundle: .module, comment: "")
        }
        static var reasonMinPlayers: String {
            NSLocalizedString("cancelMatch.reasonMinPlayers", bundle: .module, comment: "")
        }
        static var reasonWeather: String {
            NSLocalizedString("cancelMatch.reasonWeather", bundle: .module, comment: "")
        }
        static var reasonFieldUnavailable: String {
            NSLocalizedString("cancelMatch.reasonFieldUnavailable", bundle: .module, comment: "")
        }
        static var reasonOther: String {
            NSLocalizedString("cancelMatch.reasonOther", bundle: .module, comment: "")
        }
        static var reasonOtherLabel: String {
            NSLocalizedString("cancelMatch.reasonOtherLabel", bundle: .module, comment: "")
        }
        static var invalidReason: String {
            NSLocalizedString("cancelMatch.invalidReason", bundle: .module, comment: "")
        }
        static var canceledSuccess: String {
            NSLocalizedString("cancelMatch.canceledSuccess", bundle: .module, comment: "")
        }
    }

    enum MatchSupervision {
        static var title: String {
            NSLocalizedString("matchSupervision.title", bundle: .module, comment: "")
        }
        static var bestPlayer: String {
            NSLocalizedString("matchSupervision.bestPlayer", bundle: .module, comment: "")
        }
        static var bestPlayerPlaceholder: String {
            NSLocalizedString("matchSupervision.bestPlayerPlaceholder", bundle: .module, comment: "")
        }
        static var goalsPerPlayer: String {
            NSLocalizedString("matchSupervision.goalsPerPlayer", bundle: .module, comment: "")
        }
        static var externalPlayer: String {
            NSLocalizedString("matchSupervision.externalPlayer", bundle: .module, comment: "")
        }
        static var finalizeButton: String {
            NSLocalizedString("matchSupervision.finalizeButton", bundle: .module, comment: "")
        }
        static var finalizeTitle: String {
            NSLocalizedString("matchSupervision.finalizeTitle", bundle: .module, comment: "")
        }
        static var bestPlayerRequired: String {
            NSLocalizedString("matchSupervision.bestPlayerRequired", bundle: .module, comment: "")
        }
        static var completedSuccess: String {
            NSLocalizedString("matchSupervision.completedSuccess", bundle: .module, comment: "")
        }
        static var whatsappNoMvp: String {
            NSLocalizedString("matchSupervision.whatsappNoMvp", bundle: .module, comment: "")
        }
        static var playersLoadError: String {
            NSLocalizedString("matchSupervision.playersLoadError", bundle: .module, comment: "")
        }
        static var absentBadge: String {
            NSLocalizedString("matchSupervision.absentBadge", bundle: .module, comment: "")
        }
        static var markAbsent: String {
            NSLocalizedString("matchSupervision.markAbsent", bundle: .module, comment: "")
        }
        static var markPresent: String {
            NSLocalizedString("matchSupervision.markPresent", bundle: .module, comment: "")
        }
    }

    enum OrganizerHome {
        static var roleBadge: String {
            NSLocalizedString("organizerHome.roleBadge", bundle: .module, comment: "")
        }
        static func greeting(_ name: String) -> String {
            String(format: NSLocalizedString("organizerHome.greeting", bundle: .module, comment: ""), name)
        }
        static var matchesTitle: String {
            NSLocalizedString("organizerHome.matchesTitle", bundle: .module, comment: "")
        }
    }

    enum AdminMatchDetail {
        static var currentLineup: String {
            NSLocalizedString("adminMatchDetail.currentLineup", bundle: .module, comment: "")
        }
        static var teamA: String {
            NSLocalizedString("adminMatchDetail.teamA", bundle: .module, comment: "")
        }
        static var teamB: String {
            NSLocalizedString("adminMatchDetail.teamB", bundle: .module, comment: "")
        }
        static var emptySlot: String {
            NSLocalizedString("adminMatchDetail.emptySlot", bundle: .module, comment: "")
        }
        static func spotsLeft(_ count: Int) -> String {
            String(format: NSLocalizedString("adminMatchDetail.spotsLeft", bundle: .module, comment: ""), count)
        }
        static var fieldDetails: String {
            NSLocalizedString("adminMatchDetail.fieldDetails", bundle: .module, comment: "")
        }
        static var shoeType: String {
            NSLocalizedString("adminMatchDetail.shoeType", bundle: .module, comment: "")
        }
        static var fieldType: String {
            NSLocalizedString("adminMatchDetail.fieldType", bundle: .module, comment: "")
        }
        static var parking: String {
            NSLocalizedString("adminMatchDetail.parking", bundle: .module, comment: "")
        }
        static var yes: String {
            NSLocalizedString("adminMatchDetail.yes", bundle: .module, comment: "")
        }
        static var no: String {
            NSLocalizedString("adminMatchDetail.no", bundle: .module, comment: "")
        }
        static var rules: String {
            NSLocalizedString("adminMatchDetail.rules", bundle: .module, comment: "")
        }
        static var extraInfo: String {
            NSLocalizedString("adminMatchDetail.extraInfo", bundle: .module, comment: "")
        }
        static var openInMapsTitle: String {
            NSLocalizedString("adminMatchDetail.openInMapsTitle", bundle: .module, comment: "")
        }
        static var openAppleMaps: String {
            NSLocalizedString("adminMatchDetail.openAppleMaps", bundle: .module, comment: "")
        }
        static var openGoogleMaps: String {
            NSLocalizedString("adminMatchDetail.openGoogleMaps", bundle: .module, comment: "")
        }
        static var playerCount: (_ current: Int, _ total: Int) -> String {
            { current, total in
                String(format: NSLocalizedString("adminMatchDetail.playerCount", bundle: .module, comment: ""), current, total)
            }
        }
        static var playersLoadError: String {
            NSLocalizedString("adminMatchDetail.playersLoadError", bundle: .module, comment: "")
        }
        static var addGuestTitle: String {
            NSLocalizedString("adminMatchDetail.addGuestTitle", bundle: .module, comment: "")
        }
        static func addGuestToTeam(_ team: String) -> String {
            String(format: NSLocalizedString("adminMatchDetail.addGuestToTeam", bundle: .module, comment: ""), team)
        }
        static var guestNameLabel: String {
            NSLocalizedString("adminMatchDetail.guestNameLabel", bundle: .module, comment: "")
        }
        /// Stored as the guest's name when the field is left blank.
        static var guestDefaultName: String {
            NSLocalizedString("adminMatchDetail.guestDefaultName", bundle: .module, comment: "")
        }
        static func guestNameHint(_ defaultName: String) -> String {
            String(format: NSLocalizedString("adminMatchDetail.guestNameHint", bundle: .module, comment: ""), defaultName)
        }
        static var reserveGuest: String {
            NSLocalizedString("adminMatchDetail.reserveGuest", bundle: .module, comment: "")
        }
        static func removeGuest(_ name: String) -> String {
            String(format: NSLocalizedString("adminMatchDetail.removeGuest", bundle: .module, comment: ""), name)
        }
        static var guestSlotTaken: String {
            NSLocalizedString("adminMatchDetail.guestSlotTaken", bundle: .module, comment: "")
        }
        static var guestError: String {
            NSLocalizedString("adminMatchDetail.guestError", bundle: .module, comment: "")
        }
        static var guestAdded: String {
            NSLocalizedString("adminMatchDetail.guestAdded", bundle: .module, comment: "")
        }
        static var guestRemoved: String {
            NSLocalizedString("adminMatchDetail.guestRemoved", bundle: .module, comment: "")
        }
        static var whatsappGuest: String {
            NSLocalizedString("adminMatchDetail.whatsappGuest", bundle: .module, comment: "")
        }
        static var guestShortName: String {
            NSLocalizedString("adminMatchDetail.guestShortName", bundle: .module, comment: "")
        }
        static var rebalanceError: String {
            NSLocalizedString("adminMatchDetail.rebalanceError", bundle: .module, comment: "")
        }
    }

    enum MatchGender {
        static var mixed: String {
            NSLocalizedString("matchGender.mixed", bundle: .module, comment: "")
        }
        static var maleOnly: String {
            NSLocalizedString("matchGender.maleOnly", bundle: .module, comment: "")
        }
        static var femaleOnly: String {
            NSLocalizedString("matchGender.femaleOnly", bundle: .module, comment: "")
        }
    }

    enum MatchPlayerLevel {
        static var beginner: String {
            NSLocalizedString("matchPlayerLevel.beginner", bundle: .module, comment: "")
        }
        static var intermediate: String {
            NSLocalizedString("matchPlayerLevel.intermediate", bundle: .module, comment: "")
        }
        static var advanced: String {
            NSLocalizedString("matchPlayerLevel.advanced", bundle: .module, comment: "")
        }
        static var any: String {
            NSLocalizedString("matchPlayerLevel.any", bundle: .module, comment: "")
        }
    }

    enum AdminMatchStatus {
        static var scheduled: String {
            NSLocalizedString("adminMatchStatus.scheduled", bundle: .module, comment: "")
        }
        static var inProgress: String {
            NSLocalizedString("adminMatchStatus.inProgress", bundle: .module, comment: "")
        }
        static var pendingResult: String {
            NSLocalizedString("adminMatchStatus.pendingResult", bundle: .module, comment: "")
        }
        static var completed: String {
            NSLocalizedString("adminMatchStatus.completed", bundle: .module, comment: "")
        }
        static var canceled: String {
            NSLocalizedString("adminMatchStatus.canceled", bundle: .module, comment: "")
        }
    }

    enum Validation {
        static func fieldNameMaxLength(_ length: Int) -> String {
            String(format: NSLocalizedString("validation.fieldNameMaxLength", bundle: .module, comment: ""), length)
        }
        static func addressOutOfCity(_ city: String) -> String {
            String(format: NSLocalizedString("validation.addressOutOfCity", bundle: .module, comment: ""), city)
        }
        static func minimumPrice(_ fieldCost: String, _ totalRevenue: String) -> String {
            String(format: NSLocalizedString("validation.minimumPrice", bundle: .module, comment: ""), fieldCost, totalRevenue)
        }
    }

    enum FieldImages {
        static var uploadError: String {
            NSLocalizedString("fieldImages.uploadError", bundle: .module, comment: "")
        }
        static var uploadSuccess: String {
            NSLocalizedString("fieldImages.uploadSuccess", bundle: .module, comment: "")
        }
        static var updateSuccess: String {
            NSLocalizedString("fieldImages.updateSuccess", bundle: .module, comment: "")
        }
        static var deleteSuccess: String {
            NSLocalizedString("fieldImages.deleteSuccess", bundle: .module, comment: "")
        }
    }

    enum AdminPanel {
        static var emptyOngoingMatches: String {
            NSLocalizedString("admin.emptyOngoingMatches", bundle: .module, comment: "")
        }
    }

    enum AdminLocations {
        static var emptyList: String {
            NSLocalizedString("admin.emptyLocations", bundle: .module, comment: "")
        }
    }

    enum DesktopEnrollment {
        static var scanTitle: String {
            NSLocalizedString("desktopEnrollment.scanTitle", bundle: .module, comment: "")
        }
        static var scanInstruction: String {
            NSLocalizedString("desktopEnrollment.scanInstruction", bundle: .module, comment: "")
        }
        static var confirmTitle: String {
            NSLocalizedString("desktopEnrollment.confirmTitle", bundle: .module, comment: "")
        }
        static var confirmSubtitle: String {
            NSLocalizedString("desktopEnrollment.confirmSubtitle", bundle: .module, comment: "")
        }
        static var deviceLabel: String {
            NSLocalizedString("desktopEnrollment.deviceLabel", bundle: .module, comment: "")
        }
        static var appVersionLabel: String {
            NSLocalizedString("desktopEnrollment.appVersionLabel", bundle: .module, comment: "")
        }
        static var osVersionLabel: String {
            NSLocalizedString("desktopEnrollment.osVersionLabel", bundle: .module, comment: "")
        }
        static var notAvailable: String {
            NSLocalizedString("desktopEnrollment.notAvailable", bundle: .module, comment: "")
        }
        static var authorizeButton: String {
            NSLocalizedString("desktopEnrollment.authorizeButton", bundle: .module, comment: "")
        }
        static var cancelButton: String {
            NSLocalizedString("desktopEnrollment.cancelButton", bundle: .module, comment: "")
        }
        static var invalidQR: String {
            NSLocalizedString("desktopEnrollment.invalidQR", bundle: .module, comment: "")
        }
        static var successMessage: String {
            NSLocalizedString("desktopEnrollment.successMessage", bundle: .module, comment: "")
        }
        static var cameraDeniedTitle: String {
            NSLocalizedString("desktopEnrollment.cameraDeniedTitle", bundle: .module, comment: "")
        }
        static var cameraDeniedMessage: String {
            NSLocalizedString("desktopEnrollment.cameraDeniedMessage", bundle: .module, comment: "")
        }
        static var openSettings: String {
            NSLocalizedString("desktopEnrollment.openSettings", bundle: .module, comment: "")
        }
    }
}
