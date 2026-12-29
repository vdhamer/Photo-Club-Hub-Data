//
//  DataSourceLevel.swift
//  Photo Club Hub Data
//
//  Created by Claude Code (guided by Peter van den Hamer) on 01/11/2026.
//

/// The level of the JSON file that some stored data came from.
///
/// The raw value is stored as an `Int16` in CoreData, so don't renumber `cases`. Two kinds of attributes hold it, and
/// they behave differently (Data#143):
/// - `LogEntry.originatingDataSourceLevel`: the level whose file the log entry comes from. This never changes. The
///   entries of all levels are kept next to each other.
/// - `<field>DataSourceLevel`, such as `Organization.organizationWebsiteDataSourceLevel`: the level that supplied the
///   field's current value. This can change, because only one value is kept: once Level 2 supplies the field, Level 1
///   can't change it until Level 2 no longer supplies it (Organization+DataSourceLevel.swift, Data#122). So the order
///   of the cases matters. -1 (`Organization.noDataSourceLevel`) means that no file holds the field. It has no case.
///   A remark is a row of its own, so its attribute has no field name in front: `LocalizedRemark.dataSourceLevel`.
///
/// Only Level 1 files can hold a logbook today; Level 2 is expected to follow (Data#92).
/// Rows of different levels share one relationship, so a loader must only match, update or delete the rows of its own
/// level. Otherwise the `position` of a Level 1 entry and that of a Level 2 entry would be mixed up.
public enum DataSourceLevel: Int16, Sendable, CaseIterable {
    case level0 = 0
    case level1 = 1
    case level2 = 2
    case level3 = 3
}
