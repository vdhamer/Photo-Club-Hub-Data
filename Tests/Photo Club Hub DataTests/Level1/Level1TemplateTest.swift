//
//  Level1TemplateTest.swift
//  Photo Club HubTests
//
//  Created by Claude Code (guided by Peter van den Hamer) on 05/12/2026.
//

import Testing      // for macros like @Test
@testable import Photo_Club_Hub_Data
import Foundation   // for URL

// How `isTemplate` in a Level 1 file ends up in the CoreData store (Data#111).
// Every Level 1 load sets it, and a Level 2 load leaves it alone.
@MainActor @Suite("Tests the isTemplate flag in a Level 1 file") struct Level1TemplateTests {

    private let store = LogbookTestStore()

    @Test("isTemplate is read for clubs and museums, and an absent key means false")
    func isTemplateIsRead() async throws {
        await store.loadLevel1File(fileName: "TemplateFlagTest")
        #expect(try store.organization("Template Club").isTemplate == true)
        #expect(try store.organization("Template Museum").isTemplate == true)
        #expect(try store.organization("Plain Club").isTemplate == false)
        #expect(try store.organization("Explicit Plain Club").isTemplate == false)
    }

    // A Level 2 file never supplies isTemplate. If its load reset the flag, a template club would become a
    // standard club once its members were loaded, and show up with the switch off.
    @Test("A later Level 2 load keeps isTemplate") func level2KeepsIsTemplate() async throws {
        await store.loadLevel1File(fileName: "TemplateFlagTest")
        await Level2JsonReader.load(bgContext: store.makeBackgroundContext(),
                                    organizationIdPlus: OrganizationIdPlus(fullName: "Template Club",
                                                                           town: "Logtown",
                                                                           nickname: "templateClubTest"),
                                    isBeingTested: true,
                                    useOnlyInBundleFile: true)
        let club = try store.organization("Template Club")
        #expect(club.organizationWebsite == URL(string: "https://www.template-club.example.org")) // Level 2 did load
        #expect(club.isTemplate == true)
    }

    // An absent key is read as false rather than as "no change", so a maintainer can remove the flag.
    @Test("Removing the key from the Level 1 file clears isTemplate") func removedKeyClearsIsTemplate() async throws {
        await store.loadLevel1File(fileName: "TemplateFlagTest")
        #expect(try store.organization("Template Club").isTemplate == true)

        await store.loadLevel1File(fileName: "TemplateFlagChangedTest")
        #expect(try store.organization("Template Club").isTemplate == false)
    }

    @Test("A value that isn't a JSON boolean stops a Debug build, and a Release build reads it as false",
          .usesIfDebugFatalErrorSpy)
    func nonBooleanStopsDebug() async throws {
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        await store.loadLevel1File(fileName: "TemplateFlagBadTest")
        #expect(spy.messages.contains { $0.contains("Quoted Template Club has a value for isTemplate") })
        #expect(try store.organization("Quoted Template Club").isTemplate == false)
    }

    // A maintainer who copies a template file and forgets the flag would hide their real clubs (Data#111).
    @Test("isTemplate in a file not named Template* stops a Debug build, and a Release build reads it as false",
          .usesIfDebugFatalErrorSpy)
    func misplacedFlagStopsDebug() async throws {
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        await store.loadLevel1File(fileName: "misplacedTemplateTest")
        #expect(spy.messages.contains { $0.contains("Copied Template Club has isTemplate in misplacedTemplateTest") })
        #expect(try store.organization("Copied Template Club").isTemplate == false)
    }

}
