//
//  DataSourceLevelTest.swift
//  Photo Club Hub DataTests
//
//  Created by Claude Code (guided by Peter van den Hamer) on 26/12/2026.
//

import Testing
@testable import Photo_Club_Hub_Data
import CoreData // for NSManagedObjectContext
import CoreLocation // for CLLocationCoordinate2D
import SwiftyJSON // for JSON struct

// Which level's value a field gets, when more than one level can supply it (Organization+DataSourceLevel.swift).
//
// The tests follow one club's fields through a sequence of loads.
// Each load stands in for a Level 1 or Level 2 file with the given value (nil: the file has none), so they need no
// fixtures.
//
// More than one level can supply these fields:
//      * website,
//      * wikipedia,
//      * maintainerEmail,
//      * fotobondClubNumber,
//      * localizedRemarks, and
//      * the coordinates.
// The website tests stand for the first four, which share the same rule (shouldWrite).
// The last two have tests of their own, because they don't become nil when a file no longer supplies them:
// the remark's row is deleted, and the coordinates become (0,0).
@MainActor
@Suite("Which level a shared field comes from")
struct DataSourceLevelTests {

    private static let templateMax = OrganizationIdPlus(fullName: "Template Club With Maximal Data",
                                                        town: "Rotterdam",
                                                        nickname: "TemplateMaxTest")

    private func makeContext() -> NSManagedObjectContext {
        let container = PersistenceController(inMemory: true).container
        return LevelLoader.makeBgContext(ctxName: "Data source level test", usedContainer: container)
    }

    // MARK: - The website, standing for all shared fields

    // The number is the level of the file that supplies the website.
    private static let website0 = URL(string: "https://www.example.com/level0")!
    private static let website1 = URL(string: "https://www.example.com/level1")!
    private static let website1Edited = URL(string: "https://www.example.com/level1edited")!
    private static let website2 = URL(string: "https://www.example.com/level2")!
    private static let website3 = URL(string: "https://www.example.com/level3")!

    private func load(_ level: DataSourceLevel, website: URL?, overruledValues: OverruledValues? = nil,
                      into context: NSManagedObjectContext) {
        _ = Organization.findCreateUpdate(context: context, organizationTypeEnum: .club, idPlus: Self.templateMax,
                                          optionalFields: OrganizationOptionalFields(organizationWebsite: website),
                                          fileLevel: level, overruledValues: overruledValues)
    }

    // One launch, in the app's order: Level 1, then Level 2, then the comparison (LevelLoader.loadAllLevels).
    private func launch(level1Website: URL?, level2Website: URL?, into context: NSManagedObjectContext) async {
        let overruledValues = OverruledValues()
        load(.level1, website: level1Website, overruledValues: overruledValues, into: context)
        load(.level2, website: level2Website, into: context)
        await overruledValues.reportDisagreements(in: context)
    }

    private func storedWebsite(in context: NSManagedObjectContext) throws -> URL? {
        let templateMaxID = Self.templateMax.id
        return try context.performAndWait {
            try Organization.find(context: context, organizationID: templateMaxID).organizationWebsite
        }
    }

    @Test("A field that Level 2 supplies stays Level 2's, and a different Level 1 value stops a Debug build",
          .usesIfDebugFatalErrorSpy)
    func level1DisagreementStopsDebug() async throws {
        let context = makeContext()
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        load(.level2, website: Self.website2, into: context)
        await launch(level1Website: Self.website1, level2Website: Self.website2, into: context)

        #expect(spy.messages.contains {
            $0.contains("Template Club With Maximal Data has a different website in Level 1 than in Level 2")
        })
        #expect(try storedWebsite(in: context) == Self.website2) // level 2 wins
    }

    @Test("A Level 1 edit arrives for a field that the Level 2 file doesn't supply", .usesIfDebugFatalErrorSpy)
    func level1EditArrives() throws {
        let context = makeContext()
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        load(.level1, website: Self.website1, into: context)
        load(.level2, website: nil, into: context)
        load(.level1, website: Self.website1Edited, into: context) // the Level 1 file was edited

        #expect(!spy.messages.contains { $0.contains("Template Club With Maximal Data") })
        #expect(try storedWebsite(in: context) == Self.website1Edited) // latest update in level 1 wins
    }

    @Test("A field that the Level 2 file no longer supplies is cleared, and Level 1 can supply it again",
          .usesIfDebugFatalErrorSpy)
    func level1CanSupplyDroppedLevel2Field() throws {
        let context = makeContext()
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        load(.level2, website: Self.website2, into: context)
        load(.level2, website: nil, into: context) // the Level 2 file dropped its website
        #expect(try storedWebsite(in: context) == nil)
        load(.level1, website: Self.website1, into: context)

        #expect(!spy.messages.contains { $0.contains("Template Club With Maximal Data") })
        #expect(try storedWebsite(in: context) == Self.website1) // Level 1 wins because Level 2 withdrew its value
    }

    @Test("Any two levels compare the same way: the higher one wins", .usesIfDebugFatalErrorSpy)
    func higherLevelWins() async throws {
        let context = makeContext()
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        load(.level3, website: Self.website3, into: context) // a higher level that would have more authority
        let overruledValues = OverruledValues()
        load(.level0, website: Self.website0, overruledValues: overruledValues, into: context) // it disagrees
        await overruledValues.reportDisagreements(in: context)
        #expect(spy.messages.contains {
            $0.contains("Template Club With Maximal Data has a different website in Level 0 than in Level 3")
        })
        #expect(try storedWebsite(in: context) == Self.website3)

        load(.level3, website: nil, into: context) // Level 3 no longer supplies it
        load(.level0, website: Self.website0, into: context)
        #expect(try storedWebsite(in: context) == Self.website0)
    }

    @Test("When both files change to the same new website, a Debug build doesn't stop", .usesIfDebugFatalErrorSpy)
    func sameChangeInBothFilesIsNoDisagreement() async throws {
        let context = makeContext()
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        await launch(level1Website: Self.website1, level2Website: Self.website1, into: context)
        await launch(level1Website: Self.website1Edited, level2Website: Self.website1Edited, into: context)

        #expect(!spy.messages.contains { $0.contains("Template Club With Maximal Data") })
        #expect(try storedWebsite(in: context) == Self.website1Edited)
    }

    @Test("Two spellings of one website are no disagreement", .usesIfDebugFatalErrorSpy)
    func spellingIsNoDisagreement() async throws {
        let context = makeContext()
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        let otherSpelling = URL(string: "http://example.com/level2/") // the same website as website2
        load(.level2, website: Self.website2, into: context)
        await launch(level1Website: otherSpelling, level2Website: Self.website2, into: context)

        #expect(!spy.messages.contains { $0.contains("Template Club With Maximal Data") })
        #expect(try storedWebsite(in: context) == Self.website2)
    }

    @Test("In the app's load order, a Level 1 value arrives one launch after Level 2 drops the field",
          .usesIfDebugFatalErrorSpy)
    func level1ValueArrivesOneLaunchLate() async throws {
        let context = makeContext()
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        await launch(level1Website: Self.website1, level2Website: Self.website2, into: context)
        #expect(try storedWebsite(in: context) == Self.website2) // Level 2 wins because it is higher

        await launch(level1Website: Self.website1, level2Website: nil, into: context) // Level 2 file drops its website
        #expect(try storedWebsite(in: context) == nil)

        await launch(level1Website: Self.website1, level2Website: nil, into: context)
        #expect(try storedWebsite(in: context) == Self.website1)
        #expect(!spy.messages.contains { $0.contains("Template Club With Maximal Data") })
    }

    @Test("When Level 1 lists Level 2's website as bad, Level 1's own website arrives in the same load",
          .usesIfDebugFatalErrorSpy)
    func badLevel2WebsiteIsReplaced() throws {
        let context = makeContext()
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        load(.level2, website: Self.website2, into: context)

        var optionalFields = OrganizationOptionalFields(organizationWebsite: Self.website1)
        optionalFields.badWebsites = [Self.website2.absoluteString] // the Level 1 file was edited
        _ = Organization.findCreateUpdate(context: context, organizationTypeEnum: .club, idPlus: Self.templateMax,
                                          optionalFields: optionalFields, fileLevel: .level1)
        #expect(try storedWebsite(in: context) == Self.website1)

        load(.level2, website: Self.website2, into: context) // the Level 2 file still has the bad website
        #expect(try storedWebsite(in: context) == Self.website1)
        #expect(!spy.messages.contains { $0.contains("Template Club With Maximal Data") })
    }

    // MARK: - The coordinates, which become (0,0)

    // The number is the level of the file that supplies the coordinates.
    private static let pin1 = CLLocationCoordinate2DMake(51.92, 4.48)
    private static let pin2 = CLLocationCoordinate2DMake(51.91, 4.47)
    private static let nullIsland = CLLocationCoordinate2DMake(0, 0) // what the readers pass if a file has none

    private func load(_ level: DataSourceLevel, coordinates: CLLocationCoordinate2D?,
                      into context: NSManagedObjectContext) {
        _ = Organization.findCreateUpdate(context: context, organizationTypeEnum: .club, idPlus: Self.templateMax,
                                          coordinates: coordinates ?? Self.nullIsland, fileLevel: level)
    }

    private func isStored(_ pin: CLLocationCoordinate2D, in context: NSManagedObjectContext) throws -> Bool {
        let templateMaxID = Self.templateMax.id
        return try context.performAndWait {
            let club = try Organization.find(context: context, organizationID: templateMaxID)
            return club.latitude_ == pin.latitude && club.longitude_ == pin.longitude
        }
    }

    @Test("Coordinates that the Level 2 file no longer supplies become (0,0), until Level 1 writes its own")
    func droppedLevel2CoordinatesAreCleared() throws {
        let context = makeContext()

        load(.level1, coordinates: Self.pin1, into: context)
        load(.level2, coordinates: Self.pin2, into: context)
        load(.level2, coordinates: nil, into: context) // the Level 2 file dropped its coordinates
        #expect(try isStored(Self.nullIsland, in: context))

        load(.level1, coordinates: Self.pin1, into: context)
        #expect(try isStored(Self.pin1, in: context))
    }

    @Test("Coordinates that only Level 1 supplied become (0,0) when its file drops them")
    func droppedLevel1CoordinatesAreCleared() throws {
        let context = makeContext()

        load(.level1, coordinates: Self.pin1, into: context)
        #expect(try isStored(Self.pin1, in: context))

        load(.level1, coordinates: nil, into: context)
        #expect(try isStored(Self.nullIsland, in: context))
    }

    @Test("A Level 1 file without coordinates leaves those of Level 2 alone")
    func level1WithoutCoordinatesLeavesLevel2Alone() throws {
        let context = makeContext()

        load(.level2, coordinates: Self.pin2, into: context)
        load(.level1, coordinates: nil, into: context)
        #expect(try isStored(Self.pin2, in: context))
    }

    // MARK: - The remarks, which are deleted

    private func load(_ level: DataSourceLevel, dutchRemark: String?, into context: NSManagedObjectContext) {
        let remarks: [JSON] = dutchRemark.map { [JSON(["language": "NL", "value": $0])] } ?? []
        _ = Organization.findCreateUpdate(context: context, organizationTypeEnum: .club, idPlus: Self.templateMax,
                                          optionalFields: OrganizationOptionalFields(localizedRemarks: remarks),
                                          fileLevel: level)
    }

    private func storedRemarks(in context: NSManagedObjectContext) throws -> [String] {
        let templateMaxID = Self.templateMax.id
        return try context.performAndWait {
            try Organization.find(context: context, organizationID: templateMaxID).localizedRemarks
                .compactMap(\.localizedString)
        }
    }

    @Test("A remark that the Level 2 file no longer has is deleted, so that Level 1's can take its place")
    func droppedRemarkIsDeleted() throws {
        let context = makeContext()

        load(.level2, dutchRemark: "Volgens de club zelf.", into: context)
        #expect(try storedRemarks(in: context) == ["Volgens de club zelf."])

        load(.level2, dutchRemark: nil, into: context) // the Level 2 file dropped its remark
        #expect(try storedRemarks(in: context).isEmpty)

        load(.level1, dutchRemark: "Volgens de lijst.", into: context)
        #expect(try storedRemarks(in: context) == ["Volgens de lijst."])
    }
}
