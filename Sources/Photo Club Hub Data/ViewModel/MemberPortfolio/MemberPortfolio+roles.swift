//
//  MemberPortfolio+roles.swift
//  Photo Club Hub
//
//  Created by Peter van den Hamer on 20/10/2023.
//

import Foundation // for Bundle
import CoreData // for NSManagedObject

extension MemberPortfolio { // computed properties related to roles of members in their club

    /// A localized string describing the member's roles and status within the club.
    ///
    /// Builds a natural-language phrase such as `"Member"`, `"Secretary and member"`, or
    /// `"Former treasurer and admin"` by combining any status prefixes (e.g. deceased, former)
    /// with role suffixes (e.g. chairman, secretary) and a trailing membership status word.
    /// Items within each group are joined with the localized word for "and".
    ///
    /// - Parameter languageBundle: The bundle used to resolve all localized strings, allowing the result
    ///   to be rendered in a language other than the system locale.
    /// - Returns: A capitalized, trimmed phrase describing the member's roles and status.
    private func roleDescription(languageBundle: Bundle) -> String {
        var prefixList = [String]()
        let andLocalized = String(localized: "and",
                                  table: "PhotoClubHubData",
                                  bundle: languageBundle,
                                  comment: "To generate strings like \"secretary and admin\"")

        if photographer_?.isDeceased ?? false { // deceased? photographer_ is nil on a deleted row (#802)
            prefixList.append(MemberStatus.deceased.displayName(languageBundle: languageBundle))
        }

        if isFormerMember && !isHonoraryMember { // former?
            prefixList.append(MemberStatus.former.displayName(languageBundle: languageBundle))
        }

        let suffixList = activeRolesList(languageBundle: languageBundle)
                       + [membershipStatusLabel(languageBundle: languageBundle)]

        let prefixPhrase = prefixList.joined(separator: " ") // example "former"
        let suffixPhrase = suffixList.joined(separator: " \(andLocalized) ") // example "secretary and admin"
        let result = "\(prefixPhrase) \(suffixPhrase)"
        return result.trimmingCharacters(in: .whitespacesAndNewlines).capitalizingFirstLetter()
    }

    /// Returns the localized display names of all roles this member currently holds, in declaration order.
    /// - Parameter languageBundle: The bundle used to resolve localized strings.
    private func activeRolesList(languageBundle: Bundle) -> [String] {
        var roles = [String]()

        if isChairman { roles.append(MemberRole.chairman.displayName(languageBundle: languageBundle)) }
        if isViceChairman { roles.append(MemberRole.viceChairman.displayName(languageBundle: languageBundle)) }
        if isTreasurer { roles.append(MemberRole.treasurer.displayName(languageBundle: languageBundle)) }
        if isSecretary { roles.append(MemberRole.secretary.displayName(languageBundle: languageBundle)) }
        if isAdmin { roles.append(MemberRole.admin.displayName(languageBundle: languageBundle)) }
        if isOther { roles.append(MemberRole.other.displayName(languageBundle: languageBundle)) }

        return roles
    }

    /// Returns the single localized word or phrase that describes the member's primary membership status.
    ///
    /// The statuses are mutually exclusive and checked in priority order:
    /// prospective → honorary → coach → current (default).
    /// - Parameter languageBundle: The bundle used to resolve localized strings.
    private func membershipStatusLabel(languageBundle: Bundle) -> String {
        if isProspectiveMember {
            return MemberStatus.prospective.displayName(languageBundle: languageBundle)
        }

        if isHonoraryMember {
            return MemberStatus.honorary.displayName(languageBundle: languageBundle)
        }

        if isMentor {
            return MemberStatus.coach.displayName(languageBundle: languageBundle)
        }

        return MemberStatus.current.displayName(languageBundle: languageBundle)
    }

    /// Returns the localized word placed before the name of an organization that is (possibly) no longer active,
    /// or nil for any other status.
    ///
    /// `rejected` gets no prefix: the apps don't show an out-of-scope organization as a club (Data#128).
    /// The keys are separate from the member's "former", so a translation can differ for the organization.
    /// - Parameter languageBundle: The bundle used to resolve localized strings.
    private func organizationStatusPrefix(_ status: OrganizationStatus, languageBundle: Bundle) -> String? {
        switch status {
        case .inactive:
            return String(localized: "formerOrganization",
                          table: "PhotoClubHubData",
                          bundle: languageBundle,
                          comment: "Placed before the name of a club or museum that is no longer active.")
        case .possiblyInactive:
            return String(localized: "possiblyFormerOrganization",
                          table: "PhotoClubHubData",
                          bundle: languageBundle,
                          comment: "Placed before the name of a club or museum that may no longer be active.")
        case .active, .rejected:
            return nil
        }
    }

    /// Returns a localized String such as "Secretary and member of Fotogroep Argus ('s-Hertogenbosch)".
    ///
    /// For an organization that is (possibly) no longer active, a prefix precedes its name (Data#115):
    /// "Member of former Fotogroep Argus ('s-Hertogenbosch)", or "Member of former (?) …" for `possiblyInactive`.
    /// The prefix goes before the club rather than after it, because the iOS People tab truncates its two-line caption
    /// in the middle, so text appended at the end would push the club name into the ellipsis.
    /// The Clubs tab rows get the prefix too, although their section header already shows the status.
    ///
    /// One `language` sets both the words and the town, so the two cannot disagree (Data#99).
    /// The words come from that language's `.lproj` in this package (`Bundle.photoClubHubDataModuleForLanguage`).
    /// The club substring matches the Clubs tab section headers: `Organization.fullNameLocalizedTown(for:)`.
    /// With `nil`, the words come from the whole package bundle, in the system's choice of language,
    /// and the town is the stored town (`fullNameTown`).
    /// `language` has no default value, so that no caller gets the stored town by forgetting to pass one.
    /// A row whose `organization_` is nil, as on a deleted row (#802), gets only role description.
    ///
    /// - Parameter language: The language of the whole string, or `nil` for the system's language and the stored town.
    public func roleWithinClubDescription(language: Language?) -> String {
        let languageBundle: Bundle = if let language {
            Bundle.photoClubHubDataModuleForLanguage(language.isoCode)
        } else {
            Bundle.photoClubHubDataModule
        }
        let roles = roleDescription(languageBundle: languageBundle)
        guard let organization = organization_ else { return roles }

        let of2 = String(localized: "of2",
                         table: "PhotoClubHubData",
                         bundle: languageBundle,
                         comment: "<person> of <photo club>")
        let clubTown: String = if let language {
            organization.fullNameLocalizedTown(for: language)
        } else {
            organization.fullNameTown
        }
        if let prefix = organizationStatusPrefix(organization.status, languageBundle: languageBundle) {
            return "\(roles) \(of2) \(prefix) \(clubTown)"
        }
        return "\(roles) \(of2) \(clubTown)"
    }

    public var memberRolesAndStatus: MemberRolesAndStatus {
        get { // conversion from Bool to MemberRolesAndStatus dictionary
            var memberRS = MemberRolesAndStatus(roles: [:], status: [:])

            if photographer.isDeceased { memberRS.status[.deceased] = true }
            if isFormerMember { memberRS.status[.former] = true }
            if isHonoraryMember { memberRS.status[.honorary] = true}
            if isProspectiveMember { memberRS.status[.prospective] = true }
            if isMentor { memberRS.status[.coach] = true }
            if !isFormerMember && !isHonoraryMember && !isProspectiveMember && !isMentor {
                memberRS.status[.current] = true
            }

            if isChairman { memberRS.roles[.chairman] = true }
            if isViceChairman { memberRS.roles[.viceChairman] = true }
            if isTreasurer { memberRS.roles[.treasurer] = true }
            if isSecretary { memberRS.roles[.secretary] = true }
            if isAdmin { memberRS.roles[.admin] = true }
            if isOther { memberRS.roles[.other] = true }

            return memberRS
        }
        set { // merge newValue with existing dictionary
            setIfChanged(photographer, \.isDeceased, to: newValue.status[.deceased])
            setIfChanged(self, \.isFormerMember, to: newValue.status[.former])
            setIfChanged(self, \.isHonoraryMember, to: newValue.status[.honorary])
            setIfChanged(self, \.isProspectiveMember, to: newValue.status[.prospective])
            setIfChanged(self, \.isMentor, to: newValue.status[.coach])
            setIfChanged(self, \.isChairman, to: newValue.roles[.chairman])
            setIfChanged(self, \.isViceChairman, to: newValue.roles[.viceChairman])
            setIfChanged(self, \.isTreasurer, to: newValue.roles[.treasurer])
            setIfChanged(self, \.isSecretary, to: newValue.roles[.secretary])
            setIfChanged(self, \.isAdmin, to: newValue.roles[.admin])
            setIfChanged(self, \.isOther, to: newValue.roles[.other])
        }
    }

    // Writing a Core Data attribute marks its object as updated even when the value stays the same,
    // and every save of an updated object is merged into the app's viewContext (Data#122).
    // So a flag is only written when it changes. A missing key (nil) leaves the flag as it is.
    private func setIfChanged<Object: NSManagedObject>(_ object: Object,
                                                       _ keyPath: ReferenceWritableKeyPath<Object, Bool>,
                                                       to newBool: Bool?) {
        guard let newBool, object[keyPath: keyPath] != newBool else { return }
        object[keyPath: keyPath] = newBool
    }

}
