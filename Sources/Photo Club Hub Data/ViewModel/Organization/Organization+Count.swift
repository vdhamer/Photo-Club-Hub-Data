//
//  Organization+Count.swift
//  Photo Club Hub
//
//  Created by Peter van den Hamer on 28/11/2025.
//

import CoreData

extension Organization {

    /// What the apps show with all their switches for inactive and template organizations off:
    /// active organizations (Data#116) that aren't templates (Data#111).
    public static var defaultVisibilityPredicate: NSPredicate {
        NSCompoundPredicate(andPredicateWithSubpredicates: [activePredicate, nonTemplatePredicate])
    }

    /// Counts the organizations of one type that pass `visibility`.
    /// An app passes the same status and template filter that its lists use, so that a count on screen matches the
    /// list the user sees (#891, #900). That filter shouldn't include the app's switches for organization types:
    /// the iOS README says how many clubs there are, which shouldn't drop to 0 when clubs are switched off.
    public static func count(context: NSManagedObjectContext,
                             organizationTypeE: OrganizationTypeEnum,
                             visibility: NSPredicate = defaultVisibilityPredicate) -> Int {

        let organizationCount: Int = context.performAndWait {

            let organizationType: OrganizationType =
                OrganizationType.findCreateUpdate(context: context,
                                                  orgTypeName: organizationTypeE.unlocalizedSingular)
            let fetchRequest: NSFetchRequest<Organization> = Organization.fetchRequest()
            let predicateFormat: String = "organizationType_ = %@" // avoid localization
            let typePredicate = NSPredicate(format: predicateFormat, argumentArray: [organizationType])
            fetchRequest.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [typePredicate,
                                                                                         Organization.activePredicate])

            do {
                return try context.fetch(fetchRequest).count
            } catch {
                ifDebugFatalError(
                    "Failed to fetch Organizations of type \(organizationType.organizationTypeName): \(error)",
                    file: #fileID, line: #line)
                return 0
            }
        }

        return organizationCount
    }
}
