//
//  OrganizationOptionalFields.swift
//  Photo Club Hub
//
//  Created by Peter van den Hamer on 26/07/2024.
//

import CoreLocation // for URL
import SwiftyJSON // for JSON struct

// Set of parameters (with their defaults) that are used when creating objects of class Organization.
// Note that Organization is one of the entity types managed by CoreData.
// Everything in this struct is data to be stored in Core Data.
// What only controls how that data is stored, such as `fileLevel`, is a parameter of Organization.findCreateUpdate.
public struct OrganizationOptionalFields {
    var organizationWebsite: URL?
    var wikipedia: URL?
    var level2URL: URL?
    var fotobondClubNumber: FotobondClubNumber?
    var maintainerEmail: String?

    var localizedRemarks: [JSON] // defaults to an empty array instead of to nil

    // For these four, nil means leave the stored values unchanged.
    // findCreateUpdate() has many other callers with default fields, and they must not erase an organization's logbook
    // or its template flag.
    // Only Level1JsonReader sets them, which is why they aren't in the public init.
    var logEntries: [LogEntryFields]? // in array order: the only order the entries have
    var badWebsites: [String]? // as written in the file, because parsing a URL can rewrite it (Data#63)
    var status: OrganizationStatus? // separate from logEntries, because a Level 2 log won't decide this (Data#92)
    var isTemplate: Bool? // imaginary sample organizations for data maintainers (Data#111)

    public init(organizationWebsite: URL? = nil,
                level2URL: URL? = nil,
                wikipedia: URL? = nil,
                fotobondClubNumber: FotobondClubNumber? = nil,
                maintainerEmail: String? = nil,
                localizedRemarks: [JSON] = []) {
        self.organizationWebsite = organizationWebsite
        self.level2URL = level2URL
        self.wikipedia = wikipedia
        self.fotobondClubNumber = fotobondClubNumber
        self.maintainerEmail = maintainerEmail
        self.localizedRemarks = localizedRemarks
    }
}

// One element of the `logbook` array in a Level 1 file. The values mirror the file, with nil for an absent value.
// The one exception is a malformed date, which a Date can't hold, so such unusable dates are stored as nil.
struct LogEntryFields {
    let date: Date?
    let author: String?
    let text: String?
    let status: OrganizationStatus? // nil means that this entry doesn't change the organization's status

    // `date`, `author` and `text` are required and can't be blank.
    // Called before the entry is parsed, so each missing field gets a custom error message.
    // In Release the entry is kept, because it may hold a status key, such as one that brings a stopped club back.
    static func checkRequiredKeys(of jsonLogEntry: JSON, fullName: String) {
        for key in ["date", "author", "text"] {
            let value: String = (jsonLogEntry[key].string ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if value.isEmpty {
                ifDebugFatalError("Log entry in \(fullName) has no \(key), or a blank or non-text one")
            }
        }
    }
}
