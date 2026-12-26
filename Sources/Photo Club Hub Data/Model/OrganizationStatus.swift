//
//  OrganizationStatus.swift
//  Photo Club Hub
//
//  Created by Claude Code (guided by Peter van den Hamer) on 22/11/2026.
//

import Foundation // for Bundle

/// Status of a club/museum as used to determine whether or how to display it (Data#116).
///
/// Every Level 1 record has exactly one status. It is set by the `"status"` key of the record's log entries:
/// the last entry that has the key decides, and a record without such an entry is `active` by default.
/// - The enum's `rawValue` is the value of the `"status"` key in a Level 1 file, and the value stored in Core Data.
/// - An inactive organization is the counterpart of a former member, but at the club level.
/// - The apps determine how to show these states: `inactive` and `possiblyInactive` may have the same icon,
///   but a different textual description.
public enum OrganizationStatus: String, CaseIterable, Sendable {
    /// Not in scope, such as an art circle listed only so the club-list generator recognizes it. Hidden by default;
    /// the iOS app shows it, muted, only when a maintainers' Settings switch asks for it (vdhamer/Photo-Club-Hub#914).
    /// Its card and Clubs tab header say "Out of scope" (Data#128).
    case rejected

    /// In scope and active: shown with a normal pin and card in the iOS app's maps. This is the "normal" case.
    case active

    /// We are convinced that the organization is no longer active.
    case inactive

    /// There are clear signs that the organization may no longer be active.
    case possiblyInactive
}

/*
 Rendering in the iOS map tab:
    rejected → recorded for data maintenance purposes; hidden unless Settings asks for it, then a muted marker
               and the line "Out of scope"
    active → normal marker on the map
    inactive/possiblyInactive → ghost-like marker that may be visible - depending on Settings.
 The inactive vs possiblyInactive distinction can be used for variants in wording (see below).
 */

/// Localized labels for `OrganizationStatus`, in the same variants as for `MemberStatus`.
extension OrganizationStatus {
    /// The line to show below an organization's town, in the user's UI language. nil means no line, because the
    /// organization is shown normally (`active`).
    public var displayNameInUILanguage: String? { displayName(languageBundle: .photoClubHubDataModule) }

    /// The same label as `displayNameInUILanguage`, in the given language.
    /// - Parameter language: The language of the label, regardless of the system locale.
    public func displayName(language: Language) -> String? {
        displayName(languageBundle: Bundle.photoClubHubDataModuleForLanguage(language.isoCode))
    }

    /// The same label, in the language of the supplied bundle.
    /// Internal, for the same reason as `MemberRole.displayName(languageBundle:)`.
    /// - Parameter languageBundle: The whole package bundle, or a language's `.lproj` sub-bundle.
    func displayName(languageBundle: Bundle) -> String? {
        switch self {
        case .active:
            return nil
        case .rejected:
            return String(localized: "Out of scope",
                          table: "PhotoClubHubData",
                          bundle: languageBundle,
                          comment: "Label of a club or museum outside the app's scope, such as an art circle.")
        case .inactive:
            return String(localized: "No longer active",
                          table: "PhotoClubHubData",
                          bundle: languageBundle,
                          comment: "Label of a club or museum confirmed by a source to be no longer active.")
        case .possiblyInactive:
            return String(localized: "May no longer be active",
                          table: "PhotoClubHubData",
                          bundle: languageBundle,
                          comment: "Label of a club or museum suspected, without proof, to be no longer active.")
        }
    }
}
