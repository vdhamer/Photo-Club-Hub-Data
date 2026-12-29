//
//  Organization+DataSourceLevel.swift
//  Photo Club Hub Data
//
//  Created by Claude Code (guided by Peter van den Hamer) on 26/12/2026.
//

import CoreData // for NSManagedObject

// A club's Level 1 record and the club's Level 2 file can both supply the club website, the Wikipedia link,
// the maintainer's email address, the Fotobond number, the coordinates and the remark.
// The Level 2 value wins, because the club maintains that file itself (Data#122).
//
// Each of those fields has a corresponding data source level field: the level of the file that supplied its value.
// A file leaves a field unchanged if a higher level file "holds" it.
// Otherwise every launch would write Level 1's value and then Level 2's value back, and the app would merge both saves
// into its viewContext.
// A field that only Level 1 supplies stays at data source level 1, so a change in a Level 1 file is always accepted.
//
// A data source level of -1 (the model's default) means that no file "holds" the field. The field can still have a
// value: one stored before the attribute existed, or one written by code that isn't loading a file.
// It isn't nil, because Core Data returns 0 for a missing Int16, and 0 is used in this code for Level 0.
// A file that lets go of a field also clears it (Data#143), so a value removed from the file doesn't stay on screen.
// For coordinates, cleared means (0,0), which is also what they are if no file ever supplied them.
// A value from before the attribute existed stays until a file supplies the field, or until a data refresh.
//
// Coordinates count as a single field for changing, because latitude/longitude have to be mutually consistent.
// The remark consists of 0, 1, 2 or more languages. Each translation can be read on its own:
// if Level 2 only has a Dutch remark, the English one from Level 1 stays.
// The languages can contain different information (ok) or even contradict each other (nok) and nothing checks for that.

extension Organization {

    /// The data source level of a field that no file holds. Also the model's default for these attributes.
    static let noDataSourceLevel: Int16 = -1

    /// Updates a field's data source level for the file being loaded, and tells the caller whether to write the field.
    ///
    /// - A file writes a field it supplies, unless a higher level has previously filled the field.
    ///   If a higher level file filled it and the two values differ, a Debug build stops, so that the files get fixed.
    /// - A field that the file holding it no longer supplies goes back to no level (-1), and is cleared.
    ///   The next file that supplies it, whatever its level, then writes its own value again.
    /// - Any other caller (`fileLevel` is nil) writes what it supplies, and leaves the data source level alone.
    ///
    /// The data source level is only written when it changes, so loading unchanged files saves nothing.
    ///
    /// A launch loads Level 1 before Level 2.
    /// So after Level 2 drops a field that Level 1 also supplies, Level 1's value only arrives on the next launch.
    /// In the launch in between, Level 1 still finds the field held at level 2, and a Debug build stops on a
    /// disagreement that the Level 2 file has already resolved.
    /// Both are accepted, because a user can hardly tell the difference (Data#143).
    /// - Parameters:
    ///   - field: The field's name in messages.
    ///   - dataSourceLevel: The field's data source level attribute.
    ///   - fileLevel: The level of the file being loaded.
    ///   - isSupplied: Whether the file has a value for the field.
    ///   - isDifferent: Whether that value differs from the stored one.
    ///   - isEquivalent: Whether the two values mean the same, such as two spellings of one website.
    ///     Only used to decide whether two levels disagree.
    ///   - values: The stored and the file's value, for the message.
    /// - Returns: Whether the caller should write the file's value. When the file lets go of the field, that value is
    ///   the absent one, which clears the field.
    func shouldWrite(_ field: String, // swiftlint:disable:this function_parameter_count
                     _ dataSourceLevel: ReferenceWritableKeyPath<Organization, Int16>,
                     fileLevel: DataSourceLevel?,
                     isSupplied: Bool,
                     isDifferent: Bool,
                     isEquivalent: Bool? = nil,
                     values: () -> (stored: String, file: String)) -> Bool {
        guard let fileLevel else { return isSupplied && isDifferent }
        let storedLevel: Int16 = self[keyPath: dataSourceLevel]

        guard isSupplied else { // the file has no value for this field
            let isDropped: Bool = storedLevel == fileLevel.rawValue // but a file of this level supplied it earlier
            if isDropped {
                setDataSourceLevel(dataSourceLevel, to: Self.noDataSourceLevel) // so let go of the field
            }
            return isDropped && isDifferent // true makes the caller write the absent value, which clears the field
        }
        guard storedLevel <= fileLevel.rawValue else { // a higher level holds the field
            if isDifferent && !(isEquivalent ?? false) {
                reportDisagreement(field,
                                   fileLevel: fileLevel, fileValue: values().file,
                                   storedLevel: storedLevel, storedValue: values().stored)
            }
            return false
        }
        setDataSourceLevel(dataSourceLevel, to: fileLevel.rawValue)
        return isDifferent
    }

    /// Deletes every remark that the file's level holds, in a language the file no longer has.
    /// This is how a file lets go of a remark: a remark is a row of its own, so clearing it means deleting the row.
    /// - Parameters:
    ///   - isoCodes: The languages of the remarks in the file, in lowercase.
    ///   - fileLevel: The level of the file being loaded.
    /// - Returns: Whether a remark was deleted.
    func deleteDroppedRemarks(keeping isoCodes: [String], fileLevel: DataSourceLevel) -> Bool {
        var deleted: Bool = false
        for remark in localizedRemarks
        where remark.dataSourceLevel == fileLevel.rawValue && !isoCodes.contains(remark.language.isoCode) {
            managedObjectContext?.delete(remark)
            deleted = true
        }
        return deleted
    }

    func reportDisagreement(_ field: String, fileLevel: DataSourceLevel, fileValue: String,
                            storedLevel: Int16, storedValue: String) {
        ifDebugFatalError("""
                          \(fullName) has a different \(field) in Level \(fileLevel.rawValue) \
                          than in Level \(storedLevel), whose value is used. \
                          Level \(fileLevel.rawValue): "\(fileValue)". Level \(storedLevel): "\(storedValue)". \
                          Make both JSON files agree.
                          """)
    }

    private func setDataSourceLevel(_ dataSourceLevel: ReferenceWritableKeyPath<Organization, Int16>, to level: Int16) {
        if self[keyPath: dataSourceLevel] != level {
            self[keyPath: dataSourceLevel] = level
        }
    }

}
