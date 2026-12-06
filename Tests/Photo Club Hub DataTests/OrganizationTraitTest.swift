//
//  OrganizationTraitTest.swift
//  Photo Club HubTests
//
//  Created by Claude Code (guided by Peter van den Hamer) on 05/12/2026.
//

import Testing
@testable import Photo_Club_Hub_Data
import CoreData // for NSFetchRequest

// The predicates that turn the traits an app's switches show into organizations (Data#111).
// The store holds one club for each combination of status and isTemplate, each with one member, so every
// trait set can be checked against every kind of organization, both from an Organization and from a MemberPortfolio.
@MainActor @Suite("Tests the predicates for a set of OrganizationTrait") struct OrganizationTraitTests {

    private let persistenceController = PersistenceController(inMemory: true) // inMemory is important for isolation
    private var context: NSManagedObjectContext { persistenceController.container.viewContext }

    /// The clubs that each trait matches on its own.
    /// Each club is named after its status, plus " template" if it is one.
    private static let matches: [OrganizationTrait: Set<String>] = [
        .standard: ["active"],
        .inactive: ["inactive", "inactive template", "possiblyInactive", "possiblyInactive template"],
        .template: ["active template", "inactive template", "possiblyInactive template", "rejected template"],
        .rejected: ["rejected", "rejected template"]
    ]

    /// All 16 subsets of the 4 traits, the empty set included.
    /// Nonisolated because `@Test(arguments:)` reads it from outside the main actor.
    nonisolated private static let allTraitSets: [Set<OrganizationTrait>] =
        (0 ..< 1 << OrganizationTrait.allCases.count).map { bits in // bit i set means allCases[i] is in the set
            Set(OrganizationTrait.allCases.enumerated().filter { bits & (1 << $0.offset) != 0 }.map(\.element))
        }

    init() throws {
        OrganizationType.initConstants(context: context) // e.g. club
        for status in OrganizationStatus.allCases {
            for isTemplate in [false, true] {
                let name = status.rawValue + (isTemplate ? " template" : "") // e.g. "inactive template"
                let club = Organization.findCreateUpdate(context: context,
                                                         organizationTypeEnum: .club,
                                                         idPlus: OrganizationIdPlus(fullName: name,
                                                                                    town: "Traittown",
                                                                                    nickname: name))
                club.status_ = status.rawValue // set directly: the public OrganizationOptionalFields has no status
                club.isTemplate = isTemplate
                let photographer = Photographer.findCreateUpdate(context: context,
                                                                 personName: PersonName(givenName: "Jan",
                                                                                        infixName: "",
                                                                                        familyName: name))
                _ = MemberPortfolio.findCreateUpdate(bgContext: context, organization: club, photographer: photographer)
            }
        }
        try context.save()
    }

    /// The names of the clubs that `traits` matches, and the family names of the members whose club it matches.
    /// Both are club names, so the two sets can be compared directly.
    private func shown(_ traits: Set<OrganizationTrait>) throws -> (clubs: Set<String>, members: Set<String>) {
        let organizationRequest = NSFetchRequest<Organization>(entityName: "Organization")
        organizationRequest.predicate = Organization.predicate(including: traits)

        let memberRequest = NSFetchRequest<MemberPortfolio>(entityName: "MemberPortfolio")
        memberRequest.predicate = MemberPortfolio.organizationPredicate(including: traits)

        return (clubs: Set(try context.fetch(organizationRequest).map(\.fullName)),
                members: Set(try context.fetch(memberRequest).map(\.photographer.familyName)))
    }

    @Test("Each trait on its own matches its own clubs and their members", arguments: OrganizationTrait.allCases)
    func singleTrait(trait: OrganizationTrait) throws {
        let shown = try shown([trait])
        #expect(shown.clubs == Self.matches[trait])
        #expect(shown.members == Self.matches[trait])
    }

    // The any-trait rule: switching on a trait only ever adds organizations, as with the member switches.
    // The empty set is one of the 16, and matches nothing.
    @Test("A set of traits matches the clubs with at least one of them, and count agrees", arguments: allTraitSets)
    func traitSet(traits: Set<OrganizationTrait>) throws {
        let expected: Set<String> = traits.reduce(into: []) { union, trait in
            union.formUnion(Self.matches[trait] ?? [])
        }
        let shown = try shown(traits)
        #expect(shown.clubs == expected)
        #expect(shown.members == expected)
        #expect(Organization.count(context: context, organizationTypeE: .club, including: traits) == expected.count)
        #expect(Organization.count(context: context, organizationTypeE: .museum, including: traits) == 0)
    }

    @Test("Every club has at least one trait, so all traits together match every club")
    func allTraitsMatchAll() throws {
        let shown = try shown(Set(OrganizationTrait.allCases))
        #expect(shown.clubs.count == 2 * OrganizationStatus.allCases.count)
        #expect(shown.members.count == 2 * OrganizationStatus.allCases.count)
    }

}
