//
//  Organization+Count.swift
//  Photo Club Hub
//
//  Created by Peter van den Hamer on 28/11/2025.
//

import CoreData

extension Organization {

    /// Counts the organizations of one type.
    /// The counted organizations also need to have at least one of `traits` (Data#111).
    ///
    /// An app passes the traits its switches show, so that an on-screen count matches the visible list (#891, #900).
    /// The app's switch for `organizationTypeE` itself doesn't apply:
    /// the result is how many there would be on screen if that type were switched on;
    /// the iOS README says how many clubs there are, even when clubs are switched off.
    public static func count(context: NSManagedObjectContext,
                             organizationTypeE: OrganizationTypeEnum,
                             including traits: Set<OrganizationTrait>) -> Int {

        let organizationCount: Int = context.performAndWait {

            let organizationType: OrganizationType =
                OrganizationType.findCreateUpdate(context: context,
                                                  orgTypeName: organizationTypeE.unlocalizedSingular)
            let fetchRequest: NSFetchRequest<Organization> = Organization.fetchRequest()
            let predicateFormat: String = "organizationType_ = %@" // avoid localization
            let typePredicate = NSPredicate(format: predicateFormat, argumentArray: [organizationType])
            fetchRequest.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [typePredicate,
                                                                                         predicate(including: traits)])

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
