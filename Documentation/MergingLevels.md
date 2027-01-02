# Merging Level 1 and Level 2

This page is for developers who work on data loading. You do not need it to use the package. The package's [README](../README.md#the-three-level-json-data) describes the levels themselves.

A club's Level 1 data record and the club's own Level 2 file's club header can both supply certain fields, such as the club's website.
**If both do, the Level 2 value wins**, because the club maintains the Level 2 file itself. The Level 1 file is typically maintained at some regional level.

## Which fields

| JSON field | Attribute that holds its level |
|---|---|
| `website` | `Organization.organizationWebsiteDataSourceLevel` |
| `wikipedia` | `Organization.wikipediaDataSourceLevel` |
| `maintainerEmail` | `Organization.maintainerEmailDataSourceLevel` |
| `nlSpecific.fotobondNumber` | `Organization.fotobondClubNumberDataSourceLevel` |
| `coordinates` | `Organization.coordinatesDataSourceLevel`: one for the pair, because latitude and longitude belong together |
| `remark` | `LocalizedRemark.dataSourceLevel`: one per language, because each language is a row of its own |

The data store keeps one value per field, but does record the level of the file that supplied it: the field's **data source level**.
If both levels supply the same value, it counts as coming from the higher level.
A data source level of -1 means that the field has no value, or that no source file is known.
In the second case it does have a value, for example when test code isn't loading a file and is not testing which level is supposed to win.

Because a remark has one per language, Level 2 only overrules Level 1 in the languages it supplies.
If Level 2 only has a Dutch remark, an English version from Level 1 stays. Nothing checks whether the two languages say the same.

## The rule

The Level 1 and Level 2 readers pass the level of the file they are loading to `Organization.findCreateUpdate` as `fileLevel`.
For each field, `shouldWrite` (in `Organization+DataSourceLevel.swift`) then decides what needs to happen:

| The current value came from | The file has a value | The file has no value |
|---|---|---|
| no known file (-1) | The value is stored, together with the file's level. | Nothing changes. |
| a lower level | The value is stored, together with the file's level. | Nothing changes. |
| the file's own level | The value is stored, and its level stays the same. | The file dropped the field: it is cleared, and its level becomes -1. |
| a higher level | Nothing changes. If the values still differ once Level 2 has loaded, [a Debug build stops](#the-debug-stop). | Nothing changes. |

- **Level 1 skips a field whose value came from Level 2.** Otherwise every launch would write Level 1's value and then Level 2's value back, and the app would merge both saves into its `viewContext` on the main thread (vdhamer/Photo-Club-Hub#905).
- **Only changes are written.** So loading the same files again saves nothing.
- **"Cleared" depends on the field.** A remark's row is deleted. Coordinates become (0,0), as on a new install, so a marker on Null Island shows that a file lacks its mandatory coordinates. The other fields become nil.
- **A website listed in `badWebsites` counts as no value.** If the stored website gets listed, it is cleared right away, and its level becomes -1. Level 1's own website then arrives in the same load.

## Example: one website through 7 launches

`site1`, `site1-new` and `site2` are different websites, named after the level that supplies them. A dash means that the file has no website. `nil` means that no website is stored, so the app shows none. The data source level is the value of `organizationWebsiteDataSourceLevel` after the launch. A Debug build stores the same values, but stops at the end of launch #4, because `site1-new` and `site2` differ.

| Launch | Level 1 file | Level 2 file | Stored and shown | Data source level | What happened |
|:---:|:---:|:---:|:---:|:---:|---|
| #1 | `site1` | – | `site1` | 1 | Level 1 supplies the website. |
| #2 | **`site1-new`** | – | `site1-new` | 1 | An edit in Level 1 arrives. |
| #3 | `site1-new` | **`site2`** | `site2` | 2 | The club adds its own website, which wins. |
| #4 | `site1-new` | `site2` | `site2` | 2 | Level 1's website is ignored, because the stored one came from Level 2. Level 2 then supplies the same website again, so nothing is saved. |
| #5 | `site1-new` | **–** | `nil` | -1 | The club removed its website. Level 1 still skipped it, and then Level 2 cleared it. |
| #6 | `site1-new` | – | `site1-new` | 1 | Level 1's website is back. |
| #7 | **–** | – | `nil` | -1 | Level 1 removed it too. |

## What follows from the rule

### Going back to the Level 1 value takes two launches

See launches #5 and #6. Each launch loads Level 1 before Level 2, so Level 1 skips the field before Level 2 clears it. The store doesn't keep the value that lost, so Level 1's value can only return when its file is loaded again.

We accept this, because it is rare and users hardly notice it. A data refresh starts with an empty store, so it gives the final result at once. The alternative was to store one record per level and combine them when reading. That would add Core Data fields that every developer has to understand (Data#143).

### Why Level 1 loads first

`LevelLoader.loadAllLevels` saves all of Level 1 before Level 2 starts. Level 2 then sees what Level 1 wrote, so one pass gives the final value.

If a club's two files loaded at the same time, neither would see what the other wrote, and Level 1's value could end up in the store. The next launch would correct that. In the HTML app it would not be corrected for remarks, because that app deletes all remarks before every pass.

### The Debug stop

A Debug build stops if Level 1 and Level 2 supply different values: "Make both JSON files agree". Otherwise nobody would notice an outdated value in Level 1. A Release build uses the Level 2 value and carries on.

- **The files are compared once Level 2 has loaded.** While Level 1 loads, the store still has Level 2's value from an earlier launch, and the club may have changed its file since then. So Level 1 only records which of its values were overruled (`OverruledValues`). At the end of the pass, each one is compared with what is stored by then.
- **Everything has been saved by then.** One message lists all differences, for all clubs.
- **Two spellings of one website are not a difference**, such as with and without a trailing slash.
- **A new difference can be noticed one launch late.** When Level 2 first supplies another value (launch #3 in the example), Level 1 loaded before that and nothing was overruled yet.

## Why log entries work differently

A field has one current value, so the levels compete for it. A logbook is a history: the entries of every level matter, so all of them are kept.

| | Field | Log entry |
|---|---|---|
| Attribute | `<field>DataSourceLevel` | `LogEntry.originatingDataSourceLevel` |
| Meaning | the level that supplied the current value | the level whose file the entry comes from |
| Can it change? | yes | never |
| If both levels supply something | the higher level's value is kept | all entries are kept |
| A loader may change | fields whose value came from its own or a lower level, or from no known file | only the entries of its own level |

A loader must leave the entries of other levels alone, because an entry's `position` only counts within the files of one level.

Today every entry comes from Level 1. Data#92 lets Level 2 files have a logbook too.

## Known limits

- **The values from a Level 2 file that is no longer loaded stay**, until a data refresh. If Level 1 has other values, a Debug build stops at every launch. Data#39 is to solve this.
- **A value from before Data 3.12.0 that no file supplies anymore stays**, until a data refresh. Its source file isn't known, so nothing clears it.

## Where to look

- **The rule:** `shouldWrite` and `deleteDroppedRemarks` in `Organization+DataSourceLevel.swift`, and `update` in `LocalizedRemark.swift`.
- **`DataSourceLevelTest`** follows a website, coordinates and a remark through a series of loads.
- **`OverruledValuesTest`** checks when a Debug build stops, for all six fields.
- **`SecondLoadSavesNothingTest`** checks that loading the same files again saves nothing.
- **`Level2JsonReaderTest`** checks that a Level 2 file can supply all six fields.
