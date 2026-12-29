//
//  RootLevel2JsonReader.swift
//  Photo Club Hub
//
//  Created by Peter van den Hamer on 13/07/2024.
//

import CoreData // for NSManagedObjectContext
import SwiftyJSON // for JSON struct

// see TemplateMin.level2.json and TemplateMax.level2.json for example data files

class Level2JsonReader { // normally running on a background thread

    // init() does it all: it fetches the JSON data, parses it, and updates the data stored in Core Data.
    init(bgContext: NSManagedObjectContext,
         organizationIdPlus: OrganizationIdPlus,
         isBeingTested: Bool,
         useOnlyInBundleFile: Bool, // true avoids fetching the latest version from GitHub
         includeFilePath: [String] = [] // captures recursion path like ["root","museums","museumsNL"]
        ) {
        _ = FetchAndProcessFile( // FetchAndProcessFile fetches jsonData and passes it to readRootLevel2Json()
                                bgContext: bgContext,
                                fileSelector: FileSelector(organizationIdPlus: organizationIdPlus,
                                                           isBeingTested: isBeingTested),
                                fileFetchOptions: FileFetchOptions(fileType: "json",
                                                                   fileSubType: "level2", // "fgDeGender.level2.json"
                                                                   useOnlyInBundleFile: useOnlyInBundleFile,
                                                                   isBeingTested: isBeingTested,
                                                                   includeFilePath: includeFilePath),
                                fileContentProcessor: Level2JsonReader.readRootLevel2Json
        )
    }

    /// Loads the level2 file for `organizationIdPlus` on `bgContext`, suspending until it has been
    /// processed and saved. `await`ing this method is the "happens-before" relation unit tests need;
    /// the app keeps using `init` so its runtime behavior stays fire-and-forget.
    /// Mirrors `Level1JsonReader.load` (issue #760).
    ///
    /// Note the callers that matter here are the `*MembersProvider` types: when one of those runs inside
    /// its own `bgContext.perform { }` block, the nested `init` enqueues a *second* block, so a caller
    /// cannot use an empty `perform { }` as a completion barrier. Awaiting this method instead is what
    /// gives a sharp completion signal.
    static func load(bgContext: NSManagedObjectContext,
                     organizationIdPlus: OrganizationIdPlus,
                     isBeingTested: Bool,
                     useOnlyInBundleFile: Bool, // true avoids fetching the latest version from GitHub
                     includeFilePath: [String] = [] // captures recursion path like ["root","museums"]
                    ) async {
        _ = await FetchAndProcessFile.fetchAndProcess(
            bgContext: bgContext,
            fileSelector: FileSelector(organizationIdPlus: organizationIdPlus,
                                       isBeingTested: isBeingTested),
            fileFetchOptions: FileFetchOptions(fileType: "json",
                                               fileSubType: "level2", // "fgDeGender.level2.json"
                                               useOnlyInBundleFile: useOnlyInBundleFile,
                                               isBeingTested: isBeingTested,
                                               includeFilePath: includeFilePath),
            fileContentProcessor: Level2JsonReader.readRootLevel2Json
        )
    }

    // swiftlint:disable:next function_parameter_count
    @Sendable static private func readRootLevel2Json(bgContext: NSManagedObjectContext,
                                                     jsonData: String,
                                                     fileSelector: FileSelector,
                                                     useOnlyInBundleFile: Bool,
                                                     isBeingTested: Bool,
                                                     includeFilePath: [String]) {

        guard fileSelector.organizationIdPlus != nil else { // need expected id of a club
            fatalError("Missing `targetIdorganizationIdPlus` in readRootLevel2Json()")
        }
        let targetIdPlus: OrganizationIdPlus = fileSelector.organizationIdPlus! // safe due to preceding guard statement
        ifDebugPrint("Will try to Load members of club \(targetIdPlus.fullName) in background.")

        // MARK: - /
        let jsonRoot: JSON = JSON(parseJSON: jsonData) // pass the data to SwiftyJSON to parse

        // MARK: - /club
        guard jsonRoot["club"].exists() else {
            ifDebugFatalError("Cannot find `club` keyword for club \(targetIdPlus.fullName)")
            return
        }
        let jsonClub: JSON = jsonRoot["club"]

        // MARK: - /club/idPlus
        guard let idPlus = checkIdPlus(jsonClub: jsonClub,
                                       targetIdPlus: targetIdPlus,
                                       isBeingTested: isBeingTested) else {
            return // in the Debug version checkIdPlus forces a fatal error, so we never reach this point
        }

        // normally the club already exists, but if it somehow doesn't we will just have to create it
        let club: Organization = Organization.findCreateUpdate(context: bgContext,
                                                               organizationTypeEnum: OrganizationTypeEnum.club,
                                                               idPlus: idPlus)

        // MARK: - /club/coordinates and /club/optional, which may not exist
        // The club's Level 1 record can supply some of these fields too, such as the website and the remarks.
        // Once this file supplies such a field, its value wins and Level 1 can't change it
        // (Organization+DataSourceLevel.swift).
        // So this is also called when the file has no optional block: a field the file no longer supplies is then
        // released, and the club's Level 1 value can be used again.
        loadClubOptionals(bgContext: bgContext,
                          jsonOptionals: jsonClub["optional"],
                          coordinates: loadClubCoordinates(jsonClub: jsonClub, targetIdPlus: targetIdPlus),
                          club: club)

        // MARK: - /members
        if jsonRoot["members"].exists() { // could be empty (although level2.json file would only contain club data)
            let members: [JSON] = jsonRoot["members"].arrayValue
            for member in members {
                Level2JsonReader.loadMember(bgContext: bgContext, member: member, club: club)
            }
        }

        do { // saving may not be necessary because every organization is saved separately
            if bgContext.hasChanges { // optimization recommended by Apple
                try bgContext.save() // persist contents of entire Level2.json file
            }
        } catch {
            ifDebugFatalError("Error saving changes to Core Data: \(error)", file: #fileID, line: #line)
            // in release mode, the failed database update is only logged. App doesn't stop.
            ifDebugPrint("Failed to save JSON ClubList items in background")
            ifDebugFatalError("Error: failed to save Level 2 changes to Core Data")
       }

        ifDebugPrint("Completed mergeLevel2Json() in background")
    }

}
