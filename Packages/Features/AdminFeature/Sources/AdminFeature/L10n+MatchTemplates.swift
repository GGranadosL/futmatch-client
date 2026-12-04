import Foundation

extension L10n {
    enum MatchTemplates {
        private static func tr(_ key: String) -> String {
            NSLocalizedString(key, bundle: .module, comment: "")
        }

        static var title: String { tr("matchTemplates.title") }
        static var createFromScratch: String { tr("matchTemplates.createFromScratch") }
        static var savedHeading: String { tr("matchTemplates.savedHeading") }
        static var emptyMessage: String { tr("matchTemplates.emptyMessage") }
        static var loadError: String { tr("matchTemplates.loadError") }
        static var groupExpanded: String { tr("matchTemplates.groupExpanded") }
        static var groupCollapsed: String { tr("matchTemplates.groupCollapsed") }
        static var reviewHint: String { tr("matchTemplates.reviewHint") }
        static var reviewTitle: String { tr("matchTemplates.reviewTitle") }
        static var deleteAction: String { tr("matchTemplates.deleteAction") }
        static var deleteTitle: String { tr("matchTemplates.deleteTitle") }
        static var deleteConfirm: String { tr("matchTemplates.deleteConfirm") }
        static var deleted: String { tr("matchTemplates.deleted") }

        /// "2 partidos" — pluralized.
        static func count(_ count: Int) -> String {
            String.localizedStringWithFormat(tr("matchTemplates.count"), count)
        }

        /// "12 cupos" — pluralized.
        static func slots(_ count: Int) -> String {
            String.localizedStringWithFormat(tr("matchTemplates.slots"), count)
        }

        /// "$21.00 por jugador"
        static func pricePerPlayer(_ price: String) -> String {
            String(format: tr("matchTemplates.pricePerPlayer"), price)
        }

        /// "Martes · 09:00–10:00"
        static func schedule(day: String, start: String, end: String) -> String {
            String(format: tr("matchTemplates.schedule"), day, start, end)
        }

        /// Accessibility label of the row's actions menu.
        static func actions(_ schedule: String) -> String {
            String(format: tr("matchTemplates.actions"), schedule)
        }

        static func deleteMessage(fieldName: String, schedule: String) -> String {
            String(format: tr("matchTemplates.deleteMessage"), fieldName, schedule)
        }
    }
}

extension L10n.NewMatch {
    static var continueButton: String {
        NSLocalizedString("newMatch.continue", bundle: .module, comment: "")
    }
}

extension L10n.Pricing {
    /// "Park Test · Máx. 12 jugadores"
    static func subtitle(fieldName: String, maxPlayers: Int) -> String {
        String(format: NSLocalizedString("pricing.subtitle", bundle: .module, comment: ""), fieldName, maxPlayers)
    }
}
