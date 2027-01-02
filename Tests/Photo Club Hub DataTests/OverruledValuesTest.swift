//
//  OverruledValuesTest.swift
//  Photo Club Hub DataTests
//
//  Created by Claude Code (guided by Peter van den Hamer) on 30/12/2026.
//

import Testing
@testable import Photo_Club_Hub_Data
import CoreData // for NSPersistentContainer
import CoreLocation // for CLLocationCoordinate2D
import SwiftyJSON // for JSON struct

// When a Debug build stops because a club's Level 1 and Level 2 files disagree (OverruledValues.swift).
//
// The club's two fixtures hold the same values for all fields that both levels can supply.
// Each test first stores other values at level 2, as an earlier launch would have left them.
@MainActor
@Suite("When Level 1 and Level 2 disagree")
struct OverruledValuesTests {

    private static let templateMax = OrganizationIdPlus(fullName: "Template Club With Maximal Data",
                                                        town: "Rotterdam",
                                                        nickname: "TemplateMaxTest")
    private static let sharedFields: [String] = ["website", "Wikipedia link", "maintainerEmail", "Fotobond number",
                                                 "coordinates", "remark in language en", "remark in language nl"]

    // A Level 2 file whose values all differ from those in the fixtures.
    private func loadOtherLevel2Values(into container: NSPersistentContainer) {
        let remarks: [JSON] = ["EN", "NL"].map { JSON(["language": $0, "value": "Another remark"]) }
        let optionalFields = OrganizationOptionalFields(organizationWebsite: URL(string: "https://www.example.com"),
                                                        wikipedia: URL(string: "https://en.wikipedia.org/wiki/Club"),
                                                        fotobondClubNumber: FotobondClubNumber(id: 1601),
                                                        maintainerEmail: "someone@example.com",
                                                        localizedRemarks: remarks)
        _ = Organization.findCreateUpdate(
            context: LevelLoader.makeBgContext(ctxName: "Level 2 loader", usedContainer: container),
            organizationTypeEnum: .club, idPlus: Self.templateMax,
            coordinates: CLLocationCoordinate2DMake(51.5, 5.5), optionalFields: optionalFields, fileLevel: .level2)
    }

    private func loadLevel1Fixture(into container: NSPersistentContainer) async -> OverruledValues {
        let history = Level1History()
        await Level1JsonReader.load(
            bgContext: LevelLoader.makeBgContext(ctxName: "Level 1 loader", usedContainer: container),
            fileName: "clubTemplatesTest",
            isBeingTested: false,
            useOnlyInBundleFile: true,
            usedContainer: container,
            history: history)
        return history.overruledValues
    }

    private func loadLevel2Fixture(into container: NSPersistentContainer) async {
        await Level2JsonReader.load(
            bgContext: LevelLoader.makeBgContext(ctxName: "Level 2 loader", usedContainer: container),
            organizationIdPlus: Self.templateMax,
            isBeingTested: false,
            useOnlyInBundleFile: true)
    }

    @Test("No stop when both files changed every shared field to the same new value", .usesIfDebugFatalErrorSpy)
    func sameChangeInBothFiles() async throws {
        let container = PersistenceController(inMemory: true).container
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        loadOtherLevel2Values(into: container)
        let overruledValues: OverruledValues = await loadLevel1Fixture(into: container)
        // A stop at this point would end the app before Level 2 loads, and so at every launch.
        #expect(!spy.messages.contains { $0.contains(Self.templateMax.fullName) })
        await loadLevel2Fixture(into: container)
        await overruledValues.reportDisagreements(
            in: LevelLoader.makeBgContext(ctxName: "Level comparison", usedContainer: container))

        #expect(!spy.messages.contains { $0.contains(Self.templateMax.fullName) })
        let club = try Organization.find(context: container.viewContext, organizationID: Self.templateMax.id)
        #expect(club.maintainerEmail == "admin@TemplateMax.nl") // so the fixtures' values did arrive
        #expect(club.localizedRemarks.allSatisfy { $0.localizedString != "Another remark" })
    }

    @Test("One stop that names every shared field on which the files still disagree", .usesIfDebugFatalErrorSpy)
    func realDisagreement() async throws {
        let container = PersistenceController(inMemory: true).container
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        loadOtherLevel2Values(into: container)
        let overruledValues: OverruledValues = await loadLevel1Fixture(into: container)
        loadOtherLevel2Values(into: container) // the Level 2 file didn't change
        #expect(!spy.messages.contains { $0.contains(Self.templateMax.fullName) })
        await overruledValues.reportDisagreements(
            in: LevelLoader.makeBgContext(ctxName: "Level comparison", usedContainer: container))

        let messages: [String] = spy.messages.filter { $0.contains(Self.templateMax.fullName) }
        #expect(messages.count == 1)
        for field in Self.sharedFields {
            #expect(messages.first?.contains("has a different \(field) in Level 1 than in Level 2") == true)
        }
    }

    @Test("No stop when the Level 2 file dropped every shared field", .usesIfDebugFatalErrorSpy)
    func droppedByLevel2() async throws {
        let container = PersistenceController(inMemory: true).container
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        loadOtherLevel2Values(into: container)
        let overruledValues: OverruledValues = await loadLevel1Fixture(into: container)
        _ = Organization.findCreateUpdate(
            context: LevelLoader.makeBgContext(ctxName: "Level 2 loader", usedContainer: container),
            organizationTypeEnum: .club, idPlus: Self.templateMax, fileLevel: .level2)
        await overruledValues.reportDisagreements(
            in: LevelLoader.makeBgContext(ctxName: "Level comparison", usedContainer: container))

        #expect(!spy.messages.contains { $0.contains(Self.templateMax.fullName) })
    }
}
