//
//  MemberPortfolio.swift
//  Photo Club Hub
//
//  Created by Peter van den Hamer on 03/07/2021.
//

import Foundation // for Date, URL, etc.

extension MemberPortfolio: Comparable {

	public static func < (lhs: MemberPortfolio, rhs: MemberPortfolio) -> Bool {
        if lhs.photographer.fullNameFirstLast != rhs.photographer.fullNameFirstLast {
                return (lhs.photographer.fullNameFirstLast < rhs.photographer.fullNameFirstLast) // main sorting order
        } else {
            return (lhs.organization.fullName < rhs.organization.fullName) // secondary sorting criterium
        }
	}

}

extension MemberPortfolio { // expose computed properties (some related to handling optionals)

    public static let emptyPortfolioURL: String = "https://www.vdhamer.com/fgWaalre/Empty_Website/"

    // The counterparts of `Organization.activePredicate` and `Organization.inScopePredicate` (Data#116), for the
    // portfolios of those organizations, so that the Clubs tab agrees with the Maps tab (#891, #892).
    // Computed vars rather than constants, because NSPredicate isn't Sendable.
    public static var activeOrganizationPredicate: NSPredicate { // test for .active state
        NSPredicate(format: "organization_.status_ == %@", OrganizationStatus.active.rawValue)
    }

    public static var inScopeOrganizationPredicate: NSPredicate { // omit .rejected state
        NSPredicate(format: "organization_.status_ != %@", OrganizationStatus.rejected.rawValue)
    }

    // The counterpart of `Organization.predicate(including:)` (Data#111): the portfolios of those organizations.
    public static func organizationPredicate(including traits: Set<OrganizationTrait>) -> NSPredicate {
        OrganizationTrait.predicate(including: traits, keyPathPrefix: "organization_.")
    }

    public var membershipStartDate: Date? {
        get { return membershipStartDate_ }
        set { membershipStartDate_ = newValue }
    }

    public var membershipEndDate: Date? { // nil means photographer is still a club member
        get { return membershipEndDate_ }
        set {
            membershipEndDate_ = newValue
            if newValue != nil, newValue! < Date() && isFormerMember == false { // no longer a member
                isFormerMember = true
                ifDebugFatalError("Overruling former membership flag for member \(self.photographer.fullNameFirstLast)")
            }
        }
    }

    public var organization: Organization {
        if let organization = organization_ {
            return organization
        } else {
            fatalError("Error because organization is nil") // something is fundamentally wrong if this happens
        }
	}

    /// Section key for `SectionedFetchRequest`. Unlike the sort descriptors (which Core Data turns into
    /// SQL and evaluates in the store) this keypath is evaluated in Swift on every fetched object, so it
    /// must not trap: a deleted MemberPortfolio has no `organization_`, and SwiftUI can still evaluate it
    /// while the row's removal animates (issue #802). Such rows are filtered out before they are shown.
    @objc public var organizationSectionID: String { // @objc needed for SectionedFetchRequest's sectionIdentifier
        organization_?.fullNameTown ?? ""
    }

    /* https://
    stackoverflow.com/questions/25485273/swift-coredata-cannot-automatically-set-optional-attribute-on-generated-nsman
    */
    public var fotobondMemberNumber: FotobondMemberNumber? {
        get {
            if let raw: NSNumber = fotobondMemberNumber_ as NSNumber? {
                return FotobondMemberNumber(id: Int32(truncating: raw))
            } else {
                return FotobondMemberNumber(id: nil as Int32?)
            }
        }
        set {
            if let newValue, newValue.id != nil {
                fotobondMemberNumber_ = newValue.id! as NSNumber
            }
        }
    }

	public var photographer: Photographer {
        if let photographer = photographer_ {
            return photographer
        } else {
            fatalError("Error because photographer is nil") // something is fundamentally wrong if this happens
        }
	}

    public var featuredImageThumbnail: URL {
        get {
            if featuredImageThumbnail_ != nil {
                return featuredImageThumbnail_!
            } else {
                // Served over https from this package's own repo, so the default asset does not depend on
                // a private server staying reachable. See Photo-Club-Hub-Data#52.
                return URL(string: "https://raw.githubusercontent.com/vdhamer/Photo-Club-Hub-Data/" +
                           "main/images/placeholderThumbnail.jpg")!
            }
        }
        set { featuredImageThumbnail_ = newValue }
    }

    public var level3URL: URL {
        get {
            if level3URL_ == nil {
                let string = MemberPortfolio.emptyPortfolioURL
                level3URL_ = URL(string: string)!
            }
            return level3URL_!
        }
        set {
            level3URL_ = newValue
        }
    }

}
