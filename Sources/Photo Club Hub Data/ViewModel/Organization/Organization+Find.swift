//
//  Organization+Find.swift
//  Photo Club Hub
//
//  Created by Peter van den Hamer on 28/11/2025.
//

import CoreData // for Core Data access

extension Organization {

    // MARK: - find variants

    // Thin wrapper that hops onto the context's own queue, so this is safe to call from any thread.
    public static func find(context: NSManagedObjectContext, // can be foreground or background context
                            organizationID: OrganizationID) throws -> Organization {
        try context.performAndWait {
            try find_(context: context, organizationID: organizationID)
        }
    }

    private static func find_(context: NSManagedObjectContext, // can be foreground or background context
                              organizationID: OrganizationID) throws -> Organization {

        let predicateFormat: String = "fullName_ = %@ AND town_ = %@" // avoid localization
        // Note that organizationType is not an identifying attribute.
        // This implies that you cannot have 2 organizations with the same Name and Town, but of a different type.
        let predicate = NSPredicate(format: predicateFormat,
                                    argumentArray: [organizationID.fullName, organizationID.town] )
        let fetchRequest: NSFetchRequest<Organization> = Organization.fetchRequest()
        fetchRequest.predicate = predicate
        let organizations: [Organization] = (try? context.fetch(fetchRequest)) ?? []

        if organizations.count > 1 { // organization exists, but there shouldn't be multiple that satify the predicate
            ifDebugFatalError("Query returned \(organizations.count) organizations named " +
                              "\(organizationID.fullName) in \(organizationID.town)",
                              file: #fileID, line: #line) // likely deprecation of #fileID in Swift 6.0
            // in release mode, log that there are multiple clubs, but continue using the first one.
        }

        if let org = organizations.first {
            return org
        } else {
            throw CoreDataError.cantFindOrg(
                "No organization found matching \(organizationID.fullName) in \(organizationID.town)")
        }
    }

    // Thin wrapper that hops onto the context's own queue, so this is safe to call from any thread.
    public static func find(context: NSManagedObjectContext, // can be foreground or background context
                            nickname: String) throws -> Organization {
        try context.performAndWait {
            try find_(context: context, nickname: nickname)
        }
    }

    private static func find_(context: NSManagedObjectContext, // can be foreground or background context
                              nickname: String) throws -> Organization {

        let predicateFormat: String = "nickName_ = %@" // avoid localization
        // stored nicknames use plain typography, so "Witte’s Museum" also finds "Witte's Museum" (Data#100)
        let predicate = NSPredicate(format: predicateFormat, argumentArray: [nickname.normalizedTypography] )
        let fetchRequest: NSFetchRequest<Organization> = Organization.fetchRequest()
        fetchRequest.predicate = predicate
        let organizations: [Organization] = (try? context.fetch(fetchRequest)) ?? []

        if organizations.count > 1 { // organization exists, but there shouldn't be multiple that satify the predicate
            ifDebugFatalError("Query returned \(organizations.count) organizations nicknamed \(nickname)",
                              file: #fileID, line: #line) // likely deprecation of #fileID in Swift 6.0
            // in release mode, log that there are multiple clubs, but continue using the first one.
        }

        if let org = organizations.first {
            return org
        } else {
            throw CoreDataError.cantFindOrg(
                "No organization found matching nickname \(nickname)")
        }
    }

    fileprivate enum CoreDataError: Error {
        case cantFindOrg(_ message: String)
    }

}
