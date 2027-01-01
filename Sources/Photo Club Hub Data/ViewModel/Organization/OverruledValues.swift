//
//  OverruledValues.swift
//  Photo Club Hub Data
//
//  Created by Claude Code (guided by Peter van den Hamer) on 30/12/2026.
//

import CoreData // for NSManagedObjectContext

/// The values that one load pass didn't store, because a higher data level pins the field at a different value.
///
/// While Level 1 loads, the store still has what Level 2 supplied during an earlier loading pass.
/// The club's Level 2 file may have changed since then, so it is too early to know whether the two files currently disagree.
/// So an overruled value is only recorded here, and `reportDisagreements` compares it with the stored value once
/// Level 2 has loaded.
///
/// One instance per load pass, held by its `Level1History`.
/// Only public because it appears in the signature of `Organization.findCreateUpdate`.
final public class OverruledValues: Sendable {

    struct OverruledValue: Sendable {
        let organizationID: OrganizationID
        let field: String // the field's name in messages
        let fileLevel: DataSourceLevel
        let fileText: String
        let storedLevel: Int16
        let storedText: @Sendable (Organization) -> String? // reads the field again, and returns nil if it is empty
    }

    // Locked, because the files of the Include tree load concurrently.
    private let overruledValues: any LockedState<[OverruledValue]> = makeLockedState([])

    func record(_ overruledValue: OverruledValue) {
        overruledValues.withLock { $0.append(overruledValue) }
    }

    /// Stops a Debug build if a recorded value still differs from the stored one.
    /// Call it once Level 2 has loaded and saved.
    /// All differences are in one message, so they can be fixed in one go.
    func reportDisagreements(in bgContext: NSManagedObjectContext) async {
        // Copy the array, so that the lock is released before the `await` below.
        let overruledValues: [OverruledValue] = overruledValues.withLock { $0 }
        guard overruledValues.isEmpty == false else { return }

        // The stored values must be read on the context's own queue.
        // `compactMap` drops the values that no longer differ, because `disagreement` returns nil for those.
        let disagreements: [String] = await bgContext.perform {
            overruledValues.compactMap { Self.disagreement(about: $0, in: bgContext) }
        }
        guard disagreements.isEmpty == false else { return }

        // Sorted, because files load concurrently, so the order of recording can vary between runs.
        // A Release build only prints the message and continues with the stored values.
        ifDebugFatalError("""
                          Make both JSON files agree:
                          \(disagreements.sorted().joined(separator: "\n"))
                          """)
    }

    // nil if the files agree by now, or if the higher level's file dropped the field.
    private static func disagreement(about overruledValue: OverruledValue,
                                     in bgContext: NSManagedObjectContext) -> String? {
        guard let organization = try? Organization.find(context: bgContext,
                                                        organizationID: overruledValue.organizationID),
              let storedText = overruledValue.storedText(organization),
              storedText != overruledValue.fileText else { return nil }
        return """
               \(organization.fullName) has a different \(overruledValue.field) \
               in Level \(overruledValue.fileLevel.rawValue) \
               than in Level \(overruledValue.storedLevel), whose value is used. \
               Level \(overruledValue.fileLevel.rawValue): "\(overruledValue.fileText)". \
               Level \(overruledValue.storedLevel): "\(storedText)".
               """
    }

}
