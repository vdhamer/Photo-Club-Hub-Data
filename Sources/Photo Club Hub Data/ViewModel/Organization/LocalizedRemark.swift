//
//  LocalizedRemark.swift
//  Photo Club Hub
//
//  Created by Peter van den Hamer on 07/03/2024.
//

import CoreData // for NSFetchRequest and NSManagedObjectContext

extension LocalizedRemark { // expose computed properties (some related to handling optionals)

    @available(*, unavailable)
    convenience init() {
        fatalError("init() is not available. Use .findCreateUpdate instead.")
    }

    // MARK: - getters (setting is done via findCreateUpdate)

    var organization: Organization { // getter
        if let organization = organization_ {
            return organization
        } else {
            fatalError("Error because organization is nil") // something is fundamentally wrong if this happens
        }
    }

    var language: Language { // getter
        if let language = language_ {
            return language
        } else {
            fatalError("Error because language is nil") // something is fundamentally wrong if this happens
        }
    }

    // MARK: - find (if it exits) or create (if it doesn't exist) a LocalizedRemark

    // Find existing LocalizedRemark object or create a new LocalizedRemark object.
    // Thin wrapper that hops onto the context's own queue, so this is safe to call from any thread.
    static func findCreateUpdate(bgContext: NSManagedObjectContext,
                                 organization: Organization,
                                 language: Language,
                                 localizedString: String,
                                 dataSourceLevel: DataSourceLevel? = nil, // the loading file's level, see Organization
                                 overruledValues: OverruledValues? = nil // collects texts that a higher level overrules
                                ) -> Bool { // true if something got updated
        // Safe: performAndWait runs synchronously on the context's queue; nothing actually escapes.
        nonisolated(unsafe) let organization = organization
        nonisolated(unsafe) let language = language
        return bgContext.performAndWait {
            findCreateUpdate_(bgContext: bgContext,
                              organization: organization,
                              language: language,
                              localizedString: localizedString,
                              dataSourceLevel: dataSourceLevel,
                              overruledValues: overruledValues)
        }
    }

    // swiftlint:disable:next function_parameter_count
    private static func findCreateUpdate_(bgContext: NSManagedObjectContext,
                                          organization: Organization,
                                          language: Language,
                                          localizedString: String,
                                          dataSourceLevel: DataSourceLevel?,
                                          overruledValues: OverruledValues?
                                         ) -> Bool { // true if something got updated

        // Remarks are stored with plain typography, like names (Data#100). The iOS app doesn't search them, but a
        // website visitor does, with the browser's Find, which can't be relied on to match "Foto’s" when they type
        // "Foto's". Normalized here, before the comparison below, so an unchanged remark isn't seen as changed.
        let localizedString = localizedString.normalizedTypography

        // get remark if it is already in the database
        let predicateFormat: String = "organization_ = %@ AND language_ = %@" // avoid localization
        let predicate = NSPredicate(format: predicateFormat,
                                    argumentArray: [organization, language])
        let fetchRequest: NSFetchRequest<LocalizedRemark> = LocalizedRemark.fetchRequest()
        fetchRequest.predicate = predicate
        let localizedRemarks: [LocalizedRemark] = (try? bgContext.fetch(fetchRequest)) ?? [] // nil = absolute failure

        if localizedRemarks.count > 1 { // there is actually a Core Data constraint to prevent this
            ifDebugFatalError("Query returned multiple (\(localizedRemarks.count)) remarks for " +
                              "\(organization.fullNameTown) for language code \(language.isoCode)",
                              file: #fileID, line: #line) // likely deprecation of #fileID in Swift 6.0
            // in release mode, log that there are multiple clubs, but continue using the first one.
        }

        // An existing remark is always updated in place, whatever its text. Inserting a second row for a changed text
        // would be caught by the uniqueness constraint (organization_ + language_), and the loader's
        // mergeByPropertyStoreTrump then keeps the stored text, so the change would never arrive.
        if let localizedRemark = localizedRemarks.first {
            let changed: Bool = localizedRemark.update(bgContext: bgContext, localizedString: localizedString,
                                                       dataSourceLevel: dataSourceLevel,
                                                       overruledValues: overruledValues)
            do {
                if bgContext.hasChanges && Settings.extraCoreDataSaves { // optimization
                    try bgContext.save() // persist modifications in PhotoClub record
                }
            } catch {
                ifDebugFatalError("""
                                  Updating of localized remark failed \
                                  for \(organization.fullName) in language \(language.isoCode)
                                  """,
                                  file: #fileID, line: #line) // likely deprecation of #fileID in Swift 6.0
            }
            return changed // the record is already in CoreData, but one or more properties may have changed
        } else {
            let entity = NSEntityDescription.entity(forEntityName: "LocalizedRemark", in: bgContext)!
            let localizedRemark = LocalizedRemark(entity: entity, insertInto: bgContext) // bg needs special .init()
            localizedRemark.organization_ = organization
            localizedRemark.language_ = language
            _ = localizedRemark.update(bgContext: bgContext, localizedString: localizedString,
                                       dataSourceLevel: dataSourceLevel,
                                       overruledValues: overruledValues)
            do { // robustness in the (illegal?) case of a new localizedRemark without any non-identifying attributes
                if bgContext.hasChanges && Settings.extraCoreDataSaves { // optimization
                    try bgContext.save() // persist modifications in PhotoClub record
                }
            } catch {
                ifDebugFatalError("""
                                  Creation of localized remark failed \
                                  for \(organization.fullName) in language \(language.isoCode)
                                  """,
                                  file: #fileID, line: #line) // likely deprecation of #fileID in Swift 6.0
            }
            return true // something got updated
        }
    }

    // Update non-identifying attributes/properties within existing instance of class LocalizedRemark
    // Applies the same rule as `shouldWrite` does for the other fields (Documentation/MergingLevels.md).
    // Each attribute is only written when it changes, so loading an unchanged file saves nothing.
    private func update(bgContext: NSManagedObjectContext,
                        localizedString: String,
                        dataSourceLevel: DataSourceLevel?,
                        overruledValues: OverruledValues?) -> Bool { // true if something got updated
        if let dataSourceLevel, self.dataSourceLevel > dataSourceLevel.rawValue {
            // the stored remark came from a higher level
            if self.localizedString != localizedString {
                let isoCode: String = language.isoCode
                overruledValues?.record(.init(organizationID: organization.id, field: "remark in language \(isoCode)",
                                              fileLevel: dataSourceLevel, fileText: localizedString,
                                              storedLevel: self.dataSourceLevel,
                                              storedText: { organization in
                    organization.localizedRemarks.first { $0.language.isoCode == isoCode }?.localizedString
                }))
            }
            return false
        }

        var changed: Bool = false
        if let dataSourceLevel, self.dataSourceLevel != dataSourceLevel.rawValue {
            self.dataSourceLevel = dataSourceLevel.rawValue
            changed = true
        }
        if self.localizedString != localizedString {
            self.localizedString = localizedString // update string
            changed = true
        }
        return changed
    }

    // MARK: - count utility functions

    // count total number of LocalizedRemark objects in CoreData database
    // there are ways to count without fetching all records, but this func is only used for testing
    static func count(context: NSManagedObjectContext) -> Int {

        let localizedRemarkCount: Int = context.performAndWait {
            let fetchRequest: NSFetchRequest<LocalizedRemark> = LocalizedRemark.fetchRequest()
            let predicateAll = NSPredicate(format: "TRUEPREDICATE")
            fetchRequest.predicate = predicateAll

            var localizedRemarks: [LocalizedRemark]! = []

            do {
                localizedRemarks = try context.fetch(fetchRequest)
            } catch {
                ifDebugFatalError("Failed to fetch list of all LocalizedLanguages: \(error)",
                                  file: #fileID, line: #line)
                // on non-Debug version, continue with empty `localizedRemarks` array
            }
            return localizedRemarks.count
        }

        return localizedRemarkCount
    }

}
