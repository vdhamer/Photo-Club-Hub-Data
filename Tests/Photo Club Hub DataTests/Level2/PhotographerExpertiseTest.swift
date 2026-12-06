//
//  PhotographerExpertiseTest.swift
//  Photo Club HubTests
//
//  Created by Peter van den Hamer on 26/02/2025.
//

import Testing
@testable import Photo_Club_Hub_Data
import CoreData // for NSManagedObjectContext

@MainActor @Suite("Tests the Core Data PhotographerExpertise class") struct PhotographerExpertiseTest {

    private let testPersistenceController: PersistenceController
    private let context: NSManagedObjectContext
    private let photographer: Photographer

    init () {
        // Use a private in-memory store rather than PersistenceController.shared. Sharing the singleton
        // coordinator across parallel suites deadlocks (main-queue performAndWait fetches contending with
        // background-context saves) and lets suites pollute each other's records. See issue #756.
        testPersistenceController = PersistenceController(inMemory: true)
        context = testPersistenceController.container.viewContext
        context.mergePolicy = NSMergePolicy.mergeByPropertyObjectTrump
        OrganizationType.initConstants(context: context) // e.g. club

        let personName = PersonName(givenName: "John", infixName: "", familyName: "UnitTestDummy")
        let optionalFields = PhotographerOptionalFields()
        photographer = Photographer.findCreateUpdate(context: context,
                                                     personName: personName,
                                                     optionalFields: optionalFields)
    }

    @Test("Create an expertise for a photographer") func addPhotographerExpertise() {

        let expertiseID = "unitTest Expertise".canonicalCase
        let photographerExpertise = PhotographerExpertise.findCreateUpdate(
            context: context,
            photographer: photographer,
            expertise: Expertise.findCreateUpdateTemporary(context: context, id: expertiseID, names: [], usages: []))
        #expect(photographerExpertise.expertise.id == expertiseID)
        #expect(photographerExpertise.photographer === photographer)
        #expect(photographerExpertise.photographer.givenName == photographer.givenName)
        #expect(photographerExpertise.photographer.infixName == photographer.infixName)
        #expect(photographerExpertise.photographer.familyName == photographer.familyName)
    }

    @Test("Attempt to create duplicate PhotographerExpertise") func duplicatePhotographerExpertise() {

        let expertiseID = "unitTest Expertise".canonicalCase // internally expertise.id is capitalized
        let photographerExpertise1 = PhotographerExpertise.findCreateUpdate(
            context: context,
            photographer: photographer,
            expertise: Expertise.findCreateUpdateTemporary(context: context, id: expertiseID, names: [], usages: []))
        #expect(photographerExpertise1.expertise.id == expertiseID)
        #expect(photographerExpertise1.photographer === photographer)
        #expect(photographerExpertise1.photographer.givenName == photographer.givenName)
        #expect(photographerExpertise1.photographer.infixName == photographer.infixName)
        #expect(photographerExpertise1.photographer.familyName == photographer.familyName)
        PhotographerExpertise.save(context: context)

        let photographerExpertise2 = PhotographerExpertise.findCreateUpdate(
            context: context,
            photographer: photographer, // same photographer
            expertise: Expertise.findCreateUpdateTemporary(context: context, id: expertiseID,
                                                         names: [], usages: [])) // same expertise
        #expect(photographerExpertise2.expertise.id == expertiseID.canonicalCase)
        #expect(photographerExpertise2.photographer === photographer)
        #expect(photographerExpertise2.photographer.givenName == photographer.givenName)
        #expect(photographerExpertise2.photographer.infixName == photographer.infixName)
        #expect(photographerExpertise2.photographer.familyName == photographer.familyName)
        PhotographerExpertise.save(context: context)

        #expect(photographerExpertise1 == photographerExpertise2)
        #expect(PhotographerExpertise.count(context: context,
                                            expertiseID: expertiseID,
					    photographer: photographer) == 1)
    }

    // MARK: - inScopeFetchRequest

    /// Creates a photographer tagged with `expertiseID` who is a member of one club per status in `clubStatuses`.
    /// Each club is named after its status, so photographers given the same status share a club.
    private func taggedMember(familyName: String, expertiseID: String = "Architecture",
                              clubStatuses: [OrganizationStatus]) {
        let photographer = Photographer.findCreateUpdate(context: context,
                                                         personName: PersonName(givenName: "Jan", infixName: "",
                                                                                familyName: familyName),
                                                         optionalFields: PhotographerOptionalFields())
        let expertise = Expertise.findCreateUpdateTemporary(context: context, id: expertiseID, names: [], usages: [])
        _ = PhotographerExpertise.findCreateUpdate(context: context, photographer: photographer, expertise: expertise)
        for status in clubStatuses {
            let club = Organization.findCreateUpdate(context: context, organizationTypeEnum: .club,
                                                     idPlus: OrganizationIdPlus(fullName: status.rawValue,
                                                                                town: "Scopetown",
                                                                                nickname: status.rawValue))
            club.status_ = status.rawValue // set directly: the public OrganizationOptionalFields has no status
            _ = MemberPortfolio.findCreateUpdate(bgContext: context, organization: club, photographer: photographer)
        }
    }

    /// The family names of the photographers whose links `inScopeFetchRequest(expertiseID:)` fetches.
    private func inScopeNames(expertiseID: String = "Architecture") throws -> Set<String> {
        try context.save()
        let links = try context.fetch(PhotographerExpertise.inScopeFetchRequest(expertiseID: expertiseID))
        return Set(links.map(\.photographer.familyName))
    }

    @Test("A member of one club is listed unless that club is rejected", arguments: OrganizationStatus.allCases)
    func inScopeSingleClub(status: OrganizationStatus) throws {
        taggedMember(familyName: "Member", clubStatuses: [status])
        #expect(try inScopeNames() == (status == .rejected ? [] : ["Member"]))
    }

    // The ANY in the predicate: one club in scope is enough, however many rejected clubs there are.
    @Test("A member of a rejected club and an active club is listed, a member of only the rejected club is not")
    func inScopeAnyMembership() throws {
        taggedMember(familyName: "Both", clubStatuses: [.rejected, .active])
        taggedMember(familyName: "RejectedOnly", clubStatuses: [.rejected])
        #expect(try inScopeNames() == ["Both"])
    }

    @Test("Only links to the requested expertise match, in any case of its ID, and count(for:) agrees with fetch")
    func inScopeExpertiseID() throws {
        taggedMember(familyName: "Architect", clubStatuses: [.active])
        taggedMember(familyName: "Portraitist", expertiseID: "Portrait", clubStatuses: [.active])
        #expect(try inScopeNames(expertiseID: "aRCHITECTURE") == ["Architect"])
        #expect(try context.count(for: PhotographerExpertise.inScopeFetchRequest(expertiseID: "architecture")) == 1)
    }

}
