//
//  Organization+Count.swift
//  Photo Club Hub
//
//  Created by Peter van den Hamer on 28/11/2025.
//

import CoreData

extension Organization {

    /// Counts the organizations of one type that have at least one of `traits` (Data#111).
    ///
    /// No app switch applies here, neither the one for `organizationTypeE` nor those for the traits.
    /// The iOS Readme passes `[.standard]`, to state how many real clubs the app knows, whatever the switches (#900).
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
