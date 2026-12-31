//
//  Level1CoordinatesTest.swift
//  Photo Club HubTests
//
//  Created by Claude Code (guided by Peter van den Hamer) on 28/12/2026.
//

import Testing // for macros like @Test
@testable import Photo_Club_Hub_Data

// Coordinates are mandatory in a Level 1 record (Data#143).
@MainActor @Suite("Tests how Level 1 handles missing coordinates")
struct Level1CoordinatesTests {

    private let store = LogbookTestStore()

    // The spy makes ifDebugFatalError record its message and return, which is what a Release build does.
    @Test("Missing coordinates stop a Debug build, and a Release build uses (0,0)",
          .usesIfDebugFatalErrorSpy,
          arguments: ["No Coordinates Club", "No Longitude Club"])
    func missingCoordinatesStopDebug(fullName: String) async throws {
        let spy = makeIfDebugFatalErrorSpy()
        installIfDebugFatalErrorSpy(spy)
        defer { removeIfDebugFatalErrorSpy() } // spy is process-global, so remove it promptly

        await store.loadLevel1File(fileName: "coordinatesMissingTest")
        #expect(spy.messages.contains { $0.contains("\(fullName) has no `coordinates`") })

        let club = try store.organization(fullName)
        #expect(club.latitude_ == 0) // also when only the longitude is missing: half a pair is no location
        #expect(club.longitude_ == 0)
    }
}
