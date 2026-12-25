//
//  MemberPortfolio+rolesTest.swift
//  Photo Club Hub Data
//
//  Created by Claude Code (guided by Peter van den Hamer) on 07/11/2026.
//

import Testing
@testable import Photo_Club_Hub_Data
import CoreData // for NSManagedObjectContext

// roleWithinClubDescription(language:) returns a string such as "Member of Fotogroep Argus ('s-Hertogenbosch)".
//
// Two parts depend on the language: the words ("Member", "of") and the club's town. The town must match the
// Clubs tab section header shown above the string (Data#99), so that is what these tests check.
//
// These tests only check the end of the string (the club and its town), because the other words can't be checked here:
// `swift test` copies PhotoClubHubData.xcstrings into the bundle uncompiled, so each word comes back as its key
// (such as "of2"). An Xcode build compiles the catalog into en.lproj and nl.lproj and would return a localization.
@MainActor @Suite("Tests MemberPortfolio+roles") struct MemberPortfolioRolesTests {

    // MARK: - initialization

    private let testPersistenceController: PersistenceController
    private let context: NSManagedObjectContext
    private let english: Language // initialized in init()
    private let dutch: Language

    init () {
        // Use a private in-memory store rather than PersistenceController.shared. See issue #756.
        testPersistenceController = PersistenceController(inMemory: true)
        context = testPersistenceController.container.viewContext
        context.mergePolicy = NSMergePolicy.mergeByPropertyObjectTrump

        // Supported as Level 0 would mark them, without reading a Level 0 file.
        english = Language.findCreateUpdate(context: context,
                                            isoCode: "en",
                                            nameENOptional: nil,
                                            isSupportedOptional: true)
        dutch = Language.findCreateUpdate(context: context,
                                          isoCode: "nl",
                                          nameENOptional: nil,
                                          isSupportedOptional: true)
    }

    // MARK: - utilities

    // Creates a club with one member, John Doe, and returns his membership of it.
    private func johnDoe(memberOfClub fullName: String, town: String) -> MemberPortfolio {
        let organization = Organization(context: context)
        organization.fullName = fullName
        organization.town = town

        let photographer = Photographer.findCreateUpdate(context: context,
                                                         personName: PersonName(givenName: "John",
                                                                                infixName: "",
                                                                                familyName: "Doe"))
        return MemberPortfolio.findCreateUpdate(bgContext: context,
                                                organization: organization,
                                                photographer: photographer)
    }

    // Stores the town Apple's geocoder would have returned for `organization` in `language`.
    private func storeLocalizedTown(_ localizedTown: String, for organization: Organization, in language: Language) {
        let fields = LocalizedAddressFields(localizedTown: localizedTown, localizedCountry: "ExampleCountry")
        LocalizedAddress.findCreateUpdate(bgContext: context,
                                          organization: organization,
                                          language: language,
                                          newLocalizedAddressFields: fields,
                                          newCoordinates: organization.coordinates)
    }

    // MARK: - the tests

    @Test("Role string shows the club's town in the given language") func roleStringShowsLocalizedTown() {
        let member = johnDoe(memberOfClub: "Fotoclub Rheinland", town: "Köln") // fictional club
        storeLocalizedTown("Keulen", for: member.organization, in: dutch)
        storeLocalizedTown("Cologne", for: member.organization, in: english)

        #expect(member.roleWithinClubDescription(language: dutch).hasSuffix(" Fotoclub Rheinland (Keulen)"))
        #expect(member.roleWithinClubDescription(language: english).hasSuffix(" Fotoclub Rheinland (Cologne)"))
        #expect(member.roleWithinClubDescription(language: nil).hasSuffix(" Fotoclub Rheinland (Köln)")) // stored town
    }

    @Test("Role string shows the stored town if there is no LocalizedAddress")
    func roleStringWithoutLocalizedAddressShowsStoredTown() {
        let member = johnDoe(memberOfClub: "Fotogroep Voorbeeld", town: "Utrecht") // fictional club

        #expect(member.organization.localizedAddress(for: dutch) == nil)
        #expect(member.roleWithinClubDescription(language: dutch).hasSuffix(" Fotogroep Voorbeeld (Utrecht)"))
    }

    @Test("Role string shows the stored town instead of Town?") func roleStringWithUnknownTownShowsStoredTown() {
        let member = johnDoe(memberOfClub: "Fotogroep Voorbeeld", town: "Utrecht") // fictional club
        storeLocalizedTown(LocalizedAddress.unknownTown, for: member.organization, in: english)

        #expect(member.organization.localizedTown(for: english) == LocalizedAddress.unknownTown)
        #expect(member.roleWithinClubDescription(language: english).hasSuffix(" Fotogroep Voorbeeld (Utrecht)"))
    }

    @Test("Role string doesn't append (town) if the name already contains it")
    func roleStringNameContainsTownHasNoSuffix() {
        let member = johnDoe(memberOfClub: "Fotoclub Den Haag", town: "Den Haag") // fictional club
        storeLocalizedTown("The Hague", for: member.organization, in: english)

        #expect(member.roleWithinClubDescription(language: english).hasSuffix(" Fotoclub Den Haag")) // no "(The Hague)"
    }

    @Test("Role string of a row without organization or photographer is the role description alone")
    func roleStringWithoutOrganization() {
        let orphan = MemberPortfolio(context: context) // relationships are nil, as on a deleted row (#802)
        let member = johnDoe(memberOfClub: "Fotogroep Voorbeeld", town: "Utrecht") // fictional club

        #expect(orphan.organization_ == nil && orphan.photographer_ == nil)
        let orphanString = orphan.roleWithinClubDescription(language: dutch) // must not trap
        #expect(!orphanString.isEmpty)
        let memberString = member.roleWithinClubDescription(language: dutch)
        #expect(memberString.hasPrefix("\(orphanString) ")) // same roles, with " of <club>" appended
        #expect(!orphanString.contains(member.organization.fullName))
    }

    // MARK: - prefix for an organization that is (possibly) no longer active (Data#115)

    // The prefix as the function under test should look it up, so these tests pass with or without a compiled catalog.
    private func prefix(_ key: String.LocalizationValue, language: Language?) -> String {
        let bundle: Bundle = if let language {
            Bundle.photoClubHubDataModuleForLanguage(language.isoCode)
        } else {
            Bundle.photoClubHubDataModule
        }
        return String(localized: key, table: "PhotoClubHubData", bundle: bundle)
    }

    @Test("Role string marks an inactive club before its name", arguments: [true, false])
    func roleStringMarksInactiveClub(useDutch: Bool) {
        let language: Language? = useDutch ? dutch : nil
        let member = johnDoe(memberOfClub: "Fotogroep Voorbeeld", town: "Utrecht") // fictional club
        member.organization.status_ = OrganizationStatus.inactive.rawValue

        // the prefix belongs to the club name, which ends the line
        let expected = " \(prefix("formerOrganization", language: language)) Fotogroep Voorbeeld (Utrecht)"
        #expect(member.roleWithinClubDescription(language: language).hasSuffix(expected))
    }

    @Test("Role string marks a possibly inactive club before its name, in English and Dutch")
    func roleStringMarksPossiblyInactiveClub() {
        let member = johnDoe(memberOfClub: "Fotoclub Rheinland", town: "Köln") // fictional possibly inactive club
        storeLocalizedTown("Keulen", for: member.organization, in: dutch)
        storeLocalizedTown("Cologne", for: member.organization, in: english)
        member.organization.status_ = OrganizationStatus.possiblyInactive.rawValue

        let dutchPrefix = prefix("possiblyFormerOrganization", language: dutch)
        let englishPrefix = prefix("possiblyFormerOrganization", language: english)
        #expect(member.roleWithinClubDescription(language: dutch)
                    .hasSuffix(" \(dutchPrefix) Fotoclub Rheinland (Keulen)"))
        #expect(member.roleWithinClubDescription(language: english)
                    .hasSuffix(" \(englishPrefix) Fotoclub Rheinland (Cologne)"))
    }

    @Test("Role string has no prefix for an active or out-of-scope club",
          arguments: [OrganizationStatus.active, .rejected])
    func roleStringWithoutPrefix(status: OrganizationStatus) {
        let member = johnDoe(memberOfClub: "Fotogroep Voorbeeld", town: "Utrecht") // fictional club
        let unmarked = member.roleWithinClubDescription(language: dutch)
        member.organization.status_ = status.rawValue

        #expect(member.roleWithinClubDescription(language: dutch) == unmarked)
        #expect(!unmarked.contains(prefix("formerOrganization", language: dutch)))
        #expect(!unmarked.contains(prefix("possiblyFormerOrganization", language: dutch)))
    }

}
