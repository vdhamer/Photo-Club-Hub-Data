//
//  SecondLoadSavesNothingTest.swift
//  Photo Club Hub DataTests
//
//  Created by Claude Code (guided by Peter van den Hamer) on 26/12/2026.
//

import Testing
@testable import Photo_Club_Hub_Data
import CoreData // for NSManagedObjectContext, NSManagedObject
import Foundation // for NSLock, NotificationCenter

// Data#122: loading the same JSON a second time must save nothing.
//
// Every save a loader makes is merged into the app's viewContext on the main thread.
// A loader that writes a value which another loader then writes back (churn) repeats those saves on every launch,
// and vdhamer/Photo-Club-Hub#905 showed such merges keeping the main thread busy for minutes.
//
// The test loads Level 0, Level 1 and three Level 2 fixtures into one in-memory store, then loads them all again,
// and fails if any loader saves during the second pass.
// It watches NSManagedObjectContextWillSave rather than persistent history, because history does not record a save
// that only sets fields to the values they already have, while the app still merges it.
// Will-save rather than did-save, because changedValues() is still filled in at that moment, so a failure names the
// fields that flip.
//
// This pins the rule that Level 2 data overrides Level 1 data for the same club, and more generally that a higher
// level's value wins (Organization+DataSourceLevel.swift).
// Under that rule a club in both levels must end with Level 2's values on every pass without being rewritten.
// If the rule changes, these tests change with it.
// DataSourceLevelTest.swift tests the rule itself, one field at a time.
//
// The Level 2 loaders run one after another here, while LevelLoader.loadAllLevels() runs them in a task group.
// Churn between two Level 2 loaders still shows up, because both passes use the same fixed order.
//
// The fixtures were chosen for the churn sources #905 found:
// - clubTemplatesTest.level1.json and TemplateMaxTest.level2.json both describe "Template Club With Maximal Data",
//   so their remarks and club fields meet.
// - fgDeGenderTest.level2.json and fgWaalreTest.level2.json share photographers.
@MainActor
@Suite("Loading the same JSON twice saves nothing the second time")
struct SecondLoadSavesNothingTests {

    /// Records one line per object in every save, written while the save is still pending.
    ///
    /// Saves happen on the background contexts' own queues, so recording needs a lock.
    /// NSLock rather than Mutex, because the package still supports iOS 17.
    private final class SaveRecorder: @unchecked Sendable {
        private let lock = NSLock()
        private var lines: [String] = []

        func record(_ newLines: [String]) {
            lock.lock()
            defer { lock.unlock() }
            lines.append(contentsOf: newLines)
        }

        var recorded: [String] {
            lock.lock()
            defer { lock.unlock() }
            return lines
        }
    }

    private static let templateMax = OrganizationIdPlus(fullName: "Template Club With Maximal Data",
                                                        town: "Rotterdam",
                                                        nickname: "TemplateMaxTest")
    private static let deGender = OrganizationIdPlus(fullName: "Fotogroep de Gender",
                                                     town: "Eindhoven",
                                                     nickname: "fgDeGenderTest")
    private static let waalre = OrganizationIdPlus(fullName: "Fotogroep Waalre",
                                                   town: "Waalre",
                                                   nickname: "fgWaalreTest")

    // One pass in production order: Level 0, then Level 1, then Level 2.
    // Each loader gets its own context from makeBgContext, as in production, so the merge policy is production's.
    // useOnlyInBundleFile keeps the test offline and on frozen fixtures.
    // isBeingTested stays false, which keeps Level 2's check that the town in the file matches.
    private func loadAll(into container: NSPersistentContainer) async {
        await Level0JsonReader.load(
            bgContext: LevelLoader.makeBgContext(ctxName: "Level 0 loader", usedContainer: container),
            fileName: "rootTest",
            isBeingTested: false,
            useOnlyInBundleFile: true)

        await Level1JsonReader.load(
            bgContext: LevelLoader.makeBgContext(ctxName: "Level 1 loader", usedContainer: container),
            fileName: "clubTemplatesTest",
            isBeingTested: false,
            useOnlyInBundleFile: true,
            usedContainer: container)

        for idPlus in [Self.templateMax, Self.deGender, Self.waalre] {
            await Level2JsonReader.load(
                bgContext: LevelLoader.makeBgContext(ctxName: "Level 2 loader \(idPlus.nickname)",
                                                     usedContainer: container),
                organizationIdPlus: idPlus,
                isBeingTested: false,
                useOnlyInBundleFile: true)
        }
    }

    // Runs on the saving context's queue, during save(), so the context's pending changes are safe to read.
    nonisolated private static func describePendingChanges(of context: NSManagedObjectContext) -> [String] {
        let contextName = context.name ?? "unnamed context"
        func line(_ kind: String, _ object: NSManagedObject, keys: [String] = []) -> String {
            let entity = object.entity.name ?? "unknown entity"
            let keyList = keys.isEmpty ? "" : " keys \(keys.sorted())"
            return "\(contextName): \(kind) \(entity) \(object.objectID.uriRepresentation().lastPathComponent)"
                + " \(identity(of: object))\(keyList)"
        }
        var lines: [String] = []
        lines += context.insertedObjects.map { line("inserted", $0) }
        lines += context.updatedObjects.map { line("updated", $0, keys: Array($0.changedValues().keys)) }
        lines += context.deletedObjects.map { line("deleted", $0) }
        if lines.isEmpty { lines.append("\(contextName): saved with no object changes") }
        return lines
    }

    // A readable name for the object, as far as its entity has one.
    nonisolated private static func identity(of object: NSManagedObject) -> String {
        switch object {
        case let organization as Organization:
            return "\"\(organization.fullName)\" (\(organization.town))"
        case let photographer as Photographer:
            return "\"\(photographer.fullNameFirstLast)\""
        case let portfolio as MemberPortfolio:
            return "\"\(portfolio.photographer.fullNameFirstLast)\" in \"\(portfolio.organization.fullName)\""
        default:
            return ""
        }
    }

    @Test("A second load of unchanged Level 0, 1 and 2 fixtures makes no saves")
    func secondLoadSavesNothing() async {
        // A private in-memory store, so this suite neither sees nor disturbs the app's store or other tests.
        let container = PersistenceController(inMemory: true).container
        let coordinator = container.persistentStoreCoordinator

        await loadAll(into: container)

        let recorder = SaveRecorder()
        // Filtering on the coordinator matters: the notification is process-global, and other suites run in parallel.
        let observer = NotificationCenter.default.addObserver(forName: .NSManagedObjectContextWillSave,
                                                             object: nil,
                                                             queue: nil) { notification in
            guard let context = notification.object as? NSManagedObjectContext,
                  context.persistentStoreCoordinator === coordinator else { return }
            recorder.record(Self.describePendingChanges(of: context))
        }
        defer { NotificationCenter.default.removeObserver(observer) }

        await loadAll(into: container)

        let saves = recorder.recorded
        #expect(saves.isEmpty, """
                The second load saved \(saves.count) change(s):
                \(saves.sorted().joined(separator: "\n"))
                """)
    }
}
