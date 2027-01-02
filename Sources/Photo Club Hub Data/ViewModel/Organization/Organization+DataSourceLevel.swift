//
//  Organization+DataSourceLevel.swift
//  Photo Club Hub Data
//
//  Created by Claude Code (guided by Peter van den Hamer) on 26/12/2026.
//

import CoreData // for NSManagedObject

// Decides which value is stored for a field that a club's Level 1 record and its Level 2 file can both supply.
// The higher level wins.
// Documentation/MergingLevels.md explains the rule, and follows one website through a series of launches.

extension Organization {

    /// The data source level of a field without a known source file. Also the model's default for these attributes.
    /// It isn't nil, because Core Data returns 0 for a missing Int16, and 0 means Level 0.
    static let noDataSourceLevel: Int16 = -1

    /// Updates a field's data source level for the file being loaded, and tells the caller whether to write the field.
    ///
    /// - The file has a value: write it, unless the stored value came from a higher level.
    ///   If the two values differ, the file's value goes into `overruledValues`, to compare them after Level 2.
    /// - The file has no value: clear the field if a file of this level supplied it earlier.
    /// - `fileLevel` is nil, so the caller isn't passing on a file's fields: write what it supplies, and leave the
    ///   level alone.
    ///
    /// Only changes are written, so loading unchanged files saves nothing.
    /// Documentation/MergingLevels.md has an example.
    /// - Parameters:
    ///   - field: The field's name in messages.
    ///   - dataSourceLevel: The field's data source level attribute.
    ///   - fileLevel: The level of the file being loaded.
    ///   - isSupplied: Whether the file has a value for the field.
    ///   - isDifferent: Whether that value differs from the stored one.
    ///   - fileText: The file's value as text, to compare with `storedText` and for the message.
    ///   - storedText: Reads the stored value as text. Two spellings of one website must give the same text.
    ///   - overruledValues: Collects the values that a higher level overrules, to compare them once Level 2 has loaded.
    /// - Returns: Whether the caller should write the file's value. When the file no longer supplies the field, that
    ///   value is the absent one, which clears the field.
    func shouldWrite(_ field: String, // swiftlint:disable:this function_parameter_count
                     _ dataSourceLevel: ReferenceWritableKeyPath<Organization, Int16>,
                     fileLevel: DataSourceLevel?,
                     isSupplied: Bool,
                     isDifferent: Bool,
                     fileText: String?,
                     storedText: @escaping @Sendable (Organization) -> String?,
                     overruledValues: OverruledValues?) -> Bool {
        guard let fileLevel else { return isSupplied && isDifferent }
        let storedLevel: Int16 = self[keyPath: dataSourceLevel]

        guard isSupplied else { // the file has no value for this field
            let isDropped: Bool = storedLevel == fileLevel.rawValue // but a file of this level supplied it earlier
            if isDropped {
                setDataSourceLevel(dataSourceLevel, to: Self.noDataSourceLevel) // the field no longer has a source file
            }
            return isDropped && isDifferent // true makes the caller write the absent value, which clears the field
        }
        guard storedLevel <= fileLevel.rawValue else { // the stored value came from a higher level
            if isDifferent, let fileText {
                overruledValues?.record(.init(organizationID: id, field: field,
                                              fileLevel: fileLevel, fileText: fileText,
                                              storedLevel: storedLevel, storedText: storedText))
            }
            return false
        }
        setDataSourceLevel(dataSourceLevel, to: fileLevel.rawValue)
        return isDifferent
    }

    /// Deletes every remark that came from the file's level, in a language the file no longer has.
    /// A remark is a row of its own, so clearing it means deleting the row.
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

    private func setDataSourceLevel(_ dataSourceLevel: ReferenceWritableKeyPath<Organization, Int16>, to level: Int16) {
        if self[keyPath: dataSourceLevel] != level {
            self[keyPath: dataSourceLevel] = level
        }
    }

}
