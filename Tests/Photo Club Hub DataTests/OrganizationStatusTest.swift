//
//  OrganizationStatusTest.swift
//  Photo Club HubTests
//
//  Created by Claude Code (guided by Peter van den Hamer) on 22/11/2026.
//

import Testing
@testable import Photo_Club_Hub_Data
import CoreData // for NSManagedObjectContext

// The labels that the apps show below an organization's town (Data#116, Data#128).
// They are read through the public `displayName(language:)`, so the test also covers how it finds the language.
@MainActor @Suite("Tests the labels of OrganizationStatus") struct OrganizationStatusTests {

    private let testPersistenceController: PersistenceController
    private let context: NSManagedObjectContext

    init () {
        // A private in-memory store, as in OrganizationTest (#756).
        testPersistenceController = PersistenceController(inMemory: true)
        context = testPersistenceController.container.viewContext
        context.mergePolicy = NSMergePolicy.mergeByPropertyObjectTrump
    }

    private func language(_ isoCode: String) -> Language {
        Language.findCreateUpdate(context: context, isoCode: isoCode, nameENOptional: nil, isSupportedOptional: true)
    }

    @Test("The raw values are the JSON values") func rawValuesAreJsonValues() {
        #expect(OrganizationStatus.allCases.map(\.rawValue) == ["rejected", "active", "inactive", "possiblyInactive"])
    }

    @Test("Every status except active has a label") func everyStatusExceptActiveHasLabel() {
        let english = language("en")
        #expect(OrganizationStatus.rejected.displayName(language: english) == "Out of scope")
        #expect(OrganizationStatus.active.displayName(language: english) == nil)
        #expect(OrganizationStatus.inactive.displayName(language: english) == "No longer active")
        #expect(OrganizationStatus.possiblyInactive.displayName(language: english) == "May no longer be active")
    }

    // Some builds, such as `swift build` on the GitHub Cloud/runner, copy the String Catalog without compiling it.
    // They contain no Dutch translations to check.
    @Test("The labels are translated into Dutch",
          .enabled(if: Bundle.photoClubHubDataModule.path(forResource: "nl", ofType: "lproj") != nil,
                   "The String Catalog is not compiled in this build"))
    func labelsInDutch() {
        let dutch = language("nl")
        #expect(OrganizationStatus.rejected.displayName(language: dutch) == "Buiten scope")
        #expect(OrganizationStatus.inactive.displayName(language: dutch) == "Niet meer actief")
        #expect(OrganizationStatus.possiblyInactive.displayName(language: dutch) == "Mogelijk niet meer actief")
    }

}
