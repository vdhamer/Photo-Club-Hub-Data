//
//  DataSourceLevel.swift
//  Photo Club Hub Data
//
//  Created by Claude Code (guided by Peter van den Hamer) on 01/11/2026.
//

/// The level of the JSON file that some stored data came from.
///
/// The raw values are stored as `Int16` in Core Data, so don't renumber the cases.
/// They are also compared: the level with the higher raw value overrules the lower one.
///
/// Two kinds of attributes hold it:
/// - `LogEntry.originatingDataSourceLevel`: the level whose file the log entry comes from. This never changes.
/// - `<field>DataSourceLevel`, such as `Organization.organizationWebsiteDataSourceLevel`, and
///   `LocalizedRemark.dataSourceLevel`: the level that supplied the current value.
///   This can change, and is -1 (`Organization.noDataSourceLevel`) if no file holds the field.
///
/// Documentation/MergingLevels.md explains why the two differ.
public enum DataSourceLevel: Int16, Sendable, CaseIterable {
    case level0 = 0
    case level1 = 1
    case level2 = 2
    case level3 = 3
}
