//
//  OrganizationTrait.swift
//  Photo Club Hub
//
//  Created by Claude Code (guided by Peter van den Hamer) on 03/12/2026.
//

import CoreData // for NSPredicate

// MARK: - enum

/// The groups of organizations that an app's switches show or hide (Data#111), one switch per trait.
/// An organization is shown if it has at least one switched-on trait. This is similar to how iOS member switches work.
/// Organizations can have multiple traits: `Template Club That Stopped` is both `inactive` and `template`.
/// Apps pass a set of traits rather than an NSPredicate, because a set is Sendable (while NSPredicate wouldn't be).
public enum OrganizationTrait: CaseIterable, Sendable {
    /// An ordinary organization: active, and not a template or out of scope. No stored flag says this, so it is defined
    /// as having none of the other traits, like the members' "current" switch.
    case standard

    /// Stopped or probably stopped: `OrganizationStatus.inactive` or `.possiblyInactive`.
    case inactive

    /// Imaginary sample organizations for maintainers, flagged with `isTemplate` in Level 1.
    case template

    /// Out of scope (`OrganizationStatus.rejected`), such as an art circle listed only so the club-list generator
    /// knows it has been examined before, but doesn't meet the criteria. Data#125 plans to rename it.
    case rejected

    // MARK: - generate full predicate

    /// Matches the organizations with at least one of `traits`. An empty set matches nothing, as with members.
    /// It serves both Organization and MemberPortfolio fetches, so `keyPathPrefix` leads to the organization:
    /// `""` from an Organization, `"organization_."` from a MemberPortfolio.
    static func predicate(including traits: Set<OrganizationTrait>, keyPathPrefix: String) -> NSPredicate {
        guard traits.isEmpty == false else { return NSPredicate(value: false) }

        let subpredicates: [NSPredicate] = allCases // in allCases order -> result order is deterministic
            .filter { traits.contains($0) } // trait is in Set<OrganizationTrait>
            .map { $0.singlePredicate(keyPathPrefix: keyPathPrefix) }
        return NSCompoundPredicate(orPredicateWithSubpredicates: subpredicates)
    }

    // MARK: - generate a single predicate

    /// The condition for this one trait, which `predicate(including:keyPathPrefix:)` ORs with the others.
    private func singlePredicate(keyPathPrefix: String) -> NSPredicate {
        let status = keyPathPrefix + "status_"
        let isTemplate = keyPathPrefix + "isTemplate" // never nil, so testing for NO is safe

        switch self {
        case .standard:
            return NSPredicate(format: "%K == %@ AND %K == NO",
                               status, OrganizationStatus.active.rawValue, isTemplate)
        case .inactive:
            return NSPredicate(format: "%K IN %@", status, [OrganizationStatus.inactive.rawValue,
                                                            OrganizationStatus.possiblyInactive.rawValue])
        case .template:
            return NSPredicate(format: "%K == YES", isTemplate)
        case .rejected:
            return NSPredicate(format: "%K == %@", status, OrganizationStatus.rejected.rawValue)
        }
    }
}
