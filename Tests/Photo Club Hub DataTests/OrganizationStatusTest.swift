//
//  OrganizationStatusTest.swift
//  Photo Club HubTests
//
//  Created by Claude Code (guided by Peter van den Hamer) on 22/11/2026.
//

import Testing
@testable import Photo_Club_Hub_Data
import Foundation // for Bundle

// The labels that the apps show below an organization's town (Data#116, Data#128).
@Suite("Tests the labels of OrganizationStatus") struct OrganizationStatusTests {

    @Test("The raw values are the JSON values") func rawValuesAreJsonValues() {
        #expect(OrganizationStatus.allCases.map(\.rawValue) == ["rejected", "active", "inactive", "possiblyInactive"])
    }

    @Test("Every status except active has a label") func everyStatusExceptActiveHasLabel() {
        let english = Bundle.photoClubHubDataModuleForLanguage("en")
        #expect(OrganizationStatus.rejected.displayNameForHTML(languageBundle: english) ==
                "Out of scope")
        #expect(OrganizationStatus.active.displayNameForHTML(languageBundle: english) == nil)
        #expect(OrganizationStatus.inactive.displayNameForHTML(languageBundle: english) ==
                "No longer active")
        #expect(OrganizationStatus.possiblyInactive.displayNameForHTML(languageBundle: english) ==
                "May no longer be active")
    }

    // Some builds, such as `swift build` on the GitHub Cloud/runner, copy the String Catalog without compiling it.
    // They contain no Dutch translations to check.
    @Test("The labels are translated into Dutch",
          .enabled(if: Bundle.photoClubHubDataModule.path(forResource: "nl", ofType: "lproj") != nil,
                   "The String Catalog is not compiled in this build"))
    func labelsInDutch() {
        let dutch = Bundle.photoClubHubDataModuleForLanguage("nl")
        #expect(OrganizationStatus.rejected.displayNameForHTML(languageBundle: dutch) ==
                "Buiten scope")
        #expect(OrganizationStatus.inactive.displayNameForHTML(languageBundle: dutch) ==
                "Niet meer actief")
        #expect(OrganizationStatus.possiblyInactive.displayNameForHTML(languageBundle: dutch) ==
                "Mogelijk niet meer actief")
    }

}
