# Photo Club Hub Data

[![Version][stable-version]][version-url]
[![Tests][tests-shield]][tests-url]
[![Contributors][contributors-shield]][contributors-url]
[![Issues][issues-shield]][issues-url]
[![Discussions][discussions-shield]][discussions-url]
[![MIT License][license-shield]][license-url]

Swift package with the Core Data model, JSON loaders and value types shared by the Photo Club Hub apps.

Two apps currently depend on this package (the list may grow):

- **[Photo Club Hub](https://github.com/vdhamer/Photo-Club-Hub)** — the iOS app for viewing photo club member portfolios.
- **[Photo Club Hub HTML](https://github.com/vdhamer/Photo-Club-Hub-HTML)** — a macOS app that generates a static website from the same data.

Keeping the data layer in one place removes the roughly 60 files that previously had to be manually kept in sync between these two repositories.

## Where the package sits

Both apps load the published club data through this package into a database of their own. The photos themselves stay on
the clubs' websites: the apps only link to them.

```mermaid
flowchart LR
  J[("club data<br/>published files")] --> P["Photo-Club-Hub-Data<br/>shared package"]
  P --> D1[("database<br/>on the iPhone or iPad")]
  P --> D2[("database<br/>on the Mac")]
  D1 --> A["iOS app"]
  D2 --> H["HTML app"] --> W["web pages<br/>on a club website"]
  S[("photos<br/>on the club's website")] -.-> A
  S -.-> W
```

## Requirements

| | |
|---|---|
| Swift tools | 6.1 |
| Platforms | iOS 17+, macOS 14+ |
| Xcode | required, also for command-line builds — see [Core Data model](#core-data-model) |

## Adding the dependency

```swift
.package(url: "https://github.com/vdhamer/Photo-Club-Hub-Data", .upToNextMajor(from: "3.0.0"))
```

The repository name and the package name differ (hyphens versus spaces), so consumers need the two-argument product form:

```swift
.product(name: "Photo Club Hub Data", package: "Photo-Club-Hub-Data")
```

In Swift source files the module is imported using:

```swift
import Photo_Club_Hub_Data
```

## Versioning

This package uses plain [semantic versioning](https://semver.org): **MAJOR** on a change that breaks
consumers, **MINOR** on additive public API, **PATCH** on fixes. Pin it the ordinary way —
`.upToNextMajor(from: "3.0.0")`, which is also what Xcode generates by default — and a breaking
release can never arrive unasked.

- Very briefly - up to 2.11.x - the three Photo Club Hub repositories shared a version prefix as a "release train",
  with the compatibility boundary at the second position rather than the first. That made the
  conventional `.upToNextMajor` pin unsafe for anyone unaware of the local rules, so it was dropped:
  all three were aligned at **3.0.0** once and their versions float independently from then on. The
  two apps' versions are labels for their users and say nothing about this package.
- `PhotoClubHubDataVersion.semver` carries the version programmatically, because SwiftPM code cannot read its own git tag and `Bundle.module` carries no version. The release checklist asserts that this constant matches the tag being pushed, and gives the one-line check that reads it out of the tagged tree rather than the working copy (Annex F of the iOS repo's `Documentation/ReleaseProcess.md`); both apps display it, so a stale value misreports which library a binary was built against. It is also what a Level 1 file's `minimumDataPackageVersion` is compared with (see [The three-level JSON data](#the-three-level-json-data)), so a stale value can also suppress an upgrade request that should be raised, or raise one that should not.
- **No build number.** This package produces no artifact to number. A candidate handed to another
  developer is identified by its commit, which their own `Package.resolved` records automatically —
  version *and* revision. See issue #17.

## The three-level JSON data

**The JSON files are the single source of truth, and Core Data is only a local cache.** There is no central database, only a collection of JSON files that refer to each other. There are four levels, and this package loads Level 0 - 2:

| Level | Content | Typical maintainer | Loader |
|---|---|---|---|
| **0** | Reference data: languages, and supported expertises with their translations | the app's developers | `Level0JsonReader` |
| **1** | Photo clubs and museums, with town and coordinates, in a hierarchy of regional files | someone from that region | `Level1JsonReader` |
| **2** | The members of a single club, with roles, status and portfolio links | someone from that club | `Level2JsonReader` |
| **3** | Image portfolios per member | the club or its members | fetched by the apps, not by this package |

- **A higher level builds on a lower one.** Level 2 adds members to a club listed at Level 1. Not every club has reached the same level: some have shared more information than others.
- **Files keep it simple for maintainers.** A JSON file only needs an (often pre-existing) web server for hosting. For now, that only works for Level 1 files: Level 2 files are always fetched from the iOS repo.
- **The format can grow.** An app ignores keys that it doesn't know yet.
- **The cache lets the iOS app start quickly.** It shows the stored data immediately. At every launch it also reads the files again and merges in what changed, and the user interface follows automatically.

For the meaning of each field and the JSON file formats, see the [Photo Club Hub README](https://github.com/vdhamer/Photo-Club-Hub/blob/main/.github/README.md). It is written for club administrators who maintain the data, and is not duplicated here.

### Loading order

**Level 0 is awaited before Level 2 starts.** Not because loading out of order would produce a wrong value: `findCreateUpdateUndefSupported()` passes `isSupported: nil` and `Expertise.update()` only ever promotes false to true, so a sequential Level 2 then Level 0 run ends up correct either way (`LoadOrderIndependenceTest`). The rule is about contention on the `id_` uniqueness constraint: two contexts that cannot see each other's uncommitted insert both create a row, and Core Data settles that collision property by property down in the store, where the promote-only logic does not run, so a promotion can be lost until the next pass, which usually runs at the next launch (`MergePolicyTest`). The HTML app deletes all expertises before every pass, so there the next pass can't correct this. Awaiting Level 0 commits the expertises it declares before the Level 2 fan-out, leaving those loaders nothing to insert. Level 1 is awaited before Level 2 too, for a different reason: see [Fields that Level 1 and Level 2 both supply](#fields-that-level-1-and-level-2-both-supply).

The sequencing is this package's responsibility, not the consuming app's: `LevelLoader.loadAllLevels(usedContainer:)` runs one complete pass — Level 0 awaited to completion, then Level 1, then every Level 2 club loader concurrently — and returns only after the last loader has finished. An app supplies only the container to load into; the background contexts' merge policy is set here rather than by the app, because the apps used to disagree about it and this invariant depends on the sequencing rather than on the policy (see `MergePolicyTest` for characterizing the behavioral options, and `LevelLoaderTest` for the ordering assertion).

**`loadAllLevels` also takes an optional `level1RootURL`** (Photo-Club-Hub#829), which replaces the built-in `root_` file with a Level 1 root the user named.

- **The hardcoded Level 2 club list is skipped.** Those clubs are the production tree's own content and would otherwise be injected into a dataset that never listed them.
- **No bundled copy may stand in.** An external file sharing a name with an embedded one would otherwise serve this project's clubs in place of the data actually requested.
- **Level 0 is deliberately unchanged.** Its expertises and languages come from this project's own file, cost nothing when a tree external to this project never references them, and the languages are needed either way. A tree wanting its own vocabulary is better served by a Level 0 override, once there is a use case for one, than by this package guessing whose data a URL holds.
- **Includes are fetched at the URL they are written with**, with or without an override, rather than by recomposing the name against the built-in data path. That is what lets an Include tree live outside this project at all.

### Fields that Level 1 and Level 2 both supply

**The Level 2 value wins** (Data#122, Data#143). A club's Level 1 record and its own Level 2 file can both supply the website, the Wikipedia link, the `maintainerEmail`, the Fotobond number, the coordinates and the remark. The club maintains its Level 2 file itself, so it has the final say.

- **The store keeps one value, and the level that supplied it.** `Organization.organizationWebsiteDataSourceLevel` belongs to `organizationWebsite`, and so on for the other fields. It holds -1 while no file supplies the field. The remark has a row per language, so there the attribute is just `LocalizedRemark.dataSourceLevel`, and Level 2 only overrules Level 1 in the languages it supplies. The rule is in `Organization+DataSourceLevel.swift`.
- **Level 1 leaves a field alone while Level 2 supplies it.** So loading the same files again saves nothing (`SecondLoadSavesNothingTest`). A field that only Level 1 supplies still follows every edit in the Level 1 file.
- **Different values stop a Debug build**, so that the maintainer makes both files agree. Otherwise an outdated value in the Level 1 file would go unnoticed.
- **A field that a file drops is cleared.** This only happens if that file supplied the stored value. A dropped remark is deleted. Coordinates become 0,0, as on a new install, so a pin on Null Island shows that a file lacks its mandatory coordinates.
- **Going back to the Level 1 value takes two launches.** Each launch loads Level 1 before Level 2, so when Level 2 drops a field, Level 1 has already skipped it. The field stays empty until the next launch, and in a Debug build Level 1 may have reported a difference that no longer exists. Both are accepted, because users hardly notice (`DataSourceLevelTest`).
- **Loading Level 1 first gives the final value in one pass.** If a club's Level 1 record and its Level 2 file loaded at the same time, neither would see what the other wrote, and Level 1's value could end up in the store. The next pass would correct that, but it usually runs at the next launch. The HTML app deletes all remarks before every pass, so there the next pass can't correct those.
- **A Level 2 file that is no longer loaded keeps its fields**, until a data refresh. Data#39 is to solve this.

**Log entries don't overrule each other.** The entries of every level are kept, and a loader only touches those of its own level. `LogEntry.originatingDataSourceLevel` is the level whose file the entry comes from, and it never changes. It is always 1 until Level 2 files can have a logbook too (Data#92).

### Level 1 files

**A Level 1 file may trigger a recommendation to upgrade to a newer Data package** (Data#107) based on an optional `minimumDataPackageVersion` in its header, for example `set to "3.11.0"`.

- **The file loads anyway.** When `PhotoClubHubDataVersion.semver` is lower (compared number by number), the file still loads, since stale data beats having no data.
- **The app decides what to show.** The Data package has no UI of its own, so each app decides how to warn its users or its maintainer. To detect the issue, the app reads the static property `LevelLoader.newerPackageRequest` after `loadAllLevels` has returned. It is `nil` when no file sets `minimumDataPackageVersion`, or when this build meets every version requirement. Otherwise it holds the name of a requesting file and the package version that file requested. The log records every request.
- **The highest request is reported**, from the latest pass: the highest version any file asked for, so updating to it satisfies every file. When several files ask for that version, the one whose file name comes first alphabetically is named. The answer does not depend on the order in which the concurrently loading files happen to finish.
- **A malformed value** (not a dotted number) stops a Debug build and is ignored by a Release build.
- **Older apps ignore the field**, as is customary for JSON data handling. So only apps built with Data 3.9.0 or later can act on it.
- **First use case:** the old Level 1 tree stays in place, frozen, when the data moves into a folder tree (Data#106), and asks users of apps that still read it to update.

**A Level 1 file name may contain dots** (Data#106), because a file is named after its folder path, for example `afd16.NL.clubs.level1.json`.

- **The name is everything before `.level1.json`**, in any letter case (`Level1Source`).
- **Some names are rejected:** a leading, trailing or doubled dot, or text after `.json`.
- **Older apps skip them.** Data 3.9.0 can read such names, but released apps (Data 3.8.0 and older) skip an include that has one. The tree they read has to stay free of dots until Data#108 moves the data.

**A Level 1 organization that may have stopped stays in its file, with a status** (Data#91, Data#116).

- **Four values.** A log entry's `"status"` is `"rejected"` (not in scope, such as an art circle listed only so the club-list generator recognizes it), `"active"`, `"inactive"` (a source confirms it) or `"possiblyInactive"` (assumed, not confirmed). In Swift this is `OrganizationStatus`, whose `displayNameInUILanguage` gives the label for the two inactive values.
- **The logbook sets it.** The `logbook` is stored an array of `LogEntry` rows, and the last entry that has `"status"` sets `Organization.status`. The array order (rather than `date`) decides. Without such an entry the organization is `active`, and an entry with `"active"` brings it back.
- **Only Level 1 can set it today**, because only a Level 1 file can have a logbook. Once Level 2 files can too, the latest dated entry from either level will decide, except that only Level 1 can set or undo `"rejected"` (Data#92).
- **Apps can filter it themselves** by adding a predicate to their own fetches: `Organization.activePredicate` for what they show by default, `Organization.inScopePredicate` (everything except `rejected`) when the user asks to see inactive organizations too, and the same pair for portfolios, `MemberPortfolio.activeOrganizationPredicate` and `MemberPortfolio.inScopeOrganizationPredicate`.
- **Bad values stop a Debug build:** a value that isn't one of the four, a value that isn't a string, and the keys `isFormerClub` or `isFormerMuseum` that `"status"` replaced in Data 3.10.0. A Release build keeps the entry and ignores its status.

**A Level 1 file can block bad websites** by listing them in `badWebsites`. The list is stored as written, and a `website` that matches one of them (compared with `URL.canonicalString`) is never stored, whichever file supplies it.

### Bad data

**Bad data in a file stops a Debug build and is tolerated by a Release build.**

- **That suits the files this project maintains**, where whoever hits the stop can fix the file.
- **Not every file is one of those.** A Level 1 Include is fetched from the URL it is written with, so part of an Include tree, or all of it under a user-supplied root (Photo-Club-Hub#829), can live on someone else's server. A Debug build then stops on data nobody here can fix. Level 0 and Level 2 files are still always read from this project's repository.
- **A rule for files outside this project's control is still to be decided.** Data#9 raises it for clubs that host their own Level 2 file, and the same rule should cover external Level 1 files.
- **The checks cover:**
  - missing `coordinates` in a Level 1 record or a Level 2 file
  - a log entry without a usable `date`, `author` or `text`
  - a log date more than one day before the entry above it
  - a flag that isn't a JSON boolean
  - an unusable `badWebsites`
  - a `logbook` or `badWebsites` in a Level 2 file
  - a field whose value differs between a club's Level 1 record and its Level 2 file
- **Dates must be real calendar days.** Every date in every level goes through `String.extractDate()`, which accepts only a real calendar day written as `YYYY-MM-DD`. `""`, which is what a missing key reads as, means "no date". A Release build keeps a log entry even when its date is unusable, because the entry may hold the flag.

## Core Data model

The model lives at `Sources/Photo Club Hub Data/Model/Photo_Club_Hub.xcdatamodeld`. The container name is `"Photo_Club_Hub"` and must stay that way: existing iOS installations upgrade their store in place.

**Version names track this package's release, not the app's.** A version is named for the release it ships in — `Photo_Club_Hub_3_1_0` for package 3.1.0 — which is why the newest name can be well ahead of the newest *schema change*: several versions have content identical to their predecessor. That is deliberate. A shipped version must stay immutable, because stores in the field are matched by hash and editing one in place breaks automatic migration, so every release gets a fresh container to edit and duplicate content is the cheap price. The numbering earlier followed the app's releases, a leftover of the retired release train (Photo-Club-Hub#808); there is no `3_0_0`, because none was created at the time (Data#31).

Two things about this model are unusual, and both exist so that the package builds without Xcode's build system:

### The generated NSManagedObject classes are committed

Every entity is set to Codegen **Manual/None**, and the files Xcode would otherwise generate live in `Sources/Photo Club Hub Data/ViewModel/CoreDataGenerated/`. A standalone package has no Xcode codegen for bare clones or CI, so these files are the only source of truth.

**Maintenance rule:** any schema change — adding or removing an attribute or relationship — requires hand-updating the matching `+CoreDataProperties.swift`. Changing an existing attribute's *optionality* does not, as long as its generated property is already an optional reference type: Core Data declares `String` attributes as `String?` whether or not the model marks them optional. The `+CoreDataClass.swift` files are static (`class Foo: NSManagedObject {}`) and never need touching.

### A build plugin compiles the model

`swift build` has no rule for `.xcdatamodeld`: it reports the model as an unhandled file, no `.momd` reaches the resource bundle, and `PersistenceController` then trips a `fatalError` looking for it. `Plugins/CompileCoreDataModel` closes that gap by running `momc`, which is why **Xcode must be installed even for command-line builds** — `momc` ships inside Xcode, not in the Swift toolchain nor in the separate "Command Line Tools for Xcode" package.

The model is deliberately listed in the target's `exclude:` in `Package.swift`. Without that, Xcode applies its own built-in `.xcdatamodeld` rule *in addition to* the plugin and the build fails with `Multiple commands produce … Photo_Club_Hub.momd`. That exclusion is load-bearing — do not remove it.

Because the package's plugins arrive from a remote dependency, consumers may encounter Xcode's plugin-trust prompt on first resolution, and `xcodebuild` in CI may need `-skipPackagePluginValidation`. Trust is granted per package, not per plugin, so the second plugin ([linting](#linting)) adds no further prompt.

## The data-model diagrams

The entity diagrams in the Photo Club Hub README are **not** produced by Xcode. They come from the third-party [Core Data Model Editor](https://github.com/Mini-Stef/Core-Data-Model-Editor) app, which opens the `.xcdatamodeld` and exports the diagram image. Regenerate by opening the model in that app, adjusting if needed, and exporting.

![Data model](images/dataModel.png "The data model")

Two consequences worth knowing before touching anything in the model directory:

1. **`Level0`, `Level1`, `Level2` and `Level3` are placeholder entities. Do not delete them.** They only exist so the diagrams can show a legend that maps levels to their colors in the diagram.
2. **`EntityPositions.json`, `ConfigurationColors.json` and `EntityColors.json` are that app's saved state** — two per model version, tracked in git so the layout and layer coloring persists and can be shared across machines.`

## Developing app and package together

Both apps open as an `.xcodeproj`, without a workspace, and resolve this package from GitHub at the version pinned in their `Package.resolved`. A change here therefore reaches an app only after a new version is tagged and the app resolves package versions again (File ▸ Packages ▸ Update to Latest Package Versions). The maintainer does the tagging, so a change that spans both usually arrives as two pull requests: one here, and one in the app once the new version exists.

Develop and test package changes on their own: open this package's folder in Xcode, which shows its tests, or run `swift test` (see [Testing](#testing)).

Do **not** add a local checkout of this package to an app, neither with *Add Package Dependencies ▸ Add Local…* nor by dragging it into a workspace. Add Local writes the local path into the app's `project.pbxproj`, which would put untagged package code into release builds. A workspace builds the package's working tree instead of the pinned tag, and with both a project and a workspace level, settings too easily get edited at the wrong one. If GitHub cannot serve the package, each app's `CLAUDE.md` describes the stopgap: a SwiftPM mirror that resolves the pinned version from a local clone.

## Linting

SwiftLint runs on **every build**. The two apps get that from an Xcode "Run SwiftLint" build phase; a package has no `.xcodeproj` to hang a phase on, so `Plugins/RunSwiftLint` does the same job as a build tool plugin.

It shells out to whichever `swiftlint` is on `PATH`, falling back to the usual Homebrew locations, rather than depending on a SwiftLint package. That keeps SwiftLint out of both apps' dependency graphs, and keeps the build and the command line on one version. SwiftLint ships with neither Xcode nor the Swift toolchain, so it has to be installed:

```sh
brew install swiftlint
```

A missing `swiftlint` is a warning rather than a build failure, so a bare clone and CI still build. Violations are likewise warnings and do not fail the build, matching the apps' behavior. `.swiftlint.yml` relaxes no rules — it only excludes `.build` and the committed Core Data codegen (see [above](#the-generated-nsmanagedobject-classes-are-committed)).

Two consequences worth knowing:

- The plugin is attached to the library target, so **both apps lint this package whenever they build it**, and the violations appear in the app's build log against this package's file paths.
- Linting re-runs only when a Swift file in the package has changed, unlike the apps' phase, which is marked always-out-of-date.

## Testing

In Xcode, open this package's folder, choose *My Mac* as the run destination, and run the tests with ⌘U. On the command line:

```sh
swift test
```

Both run the same tests, with one difference: Xcode compiles the string catalog and `swift test` does not (see the known issues below).

Every suite runs against its own in-memory Core Data store.

### Tests run against frozen data

**Policy: a test that needs JSON reads a fixture from `Tests/Photo Club Hub DataTests/JSON/`, never a production file from `Sources/Photo Club Hub Data/JSON/` and never over the network.** Fixtures are deliberately allowed to drift from the production files they were taken from — a fixture may be a year old, and that is the point: a test asserts against data it owns, so editing production data cannot turn this suite red.

In production the readers fetch from `https://raw.githubusercontent.com/vdhamer/Photo-Club-Hub/main/JSON/` and fall back to `Bundle.module`. `useOnlyInBundleFile: true` bypasses the remote read, and every reader call site in the tests passes it, so **a `swift test` run makes no HTTP requests at all**.

To re-verify that claim after changing reader code, temporarily point `dataSourcePath` in `FetchAndProcessFile.swift` at an unresolvable host and run the suite: every attempted fetch then prints "Could not access online file", so zero such lines means zero attempts. Counting those lines against the real URL proves nothing — a *successful* fetch prints nothing at all.

Two guardrails keep it that way:

1. **`useOnlyInBundleFile` has no default value.** Every call site must state its intent, so a new test that simply forgets the argument is a compile error rather than a silent live read.
2. **Every fixture file name ends in `Test`** — `rootTest.level0.json`, `languagesTest.level0.json`, `museumsTest.level1.json`, `fgDeGenderTest.level2.json` — so no fixture can share its name with a production file. The fixture name is what composes the remote URL, so a name production never uses guarantees a 404 and therefore the bundle copy, even if guardrail 1 is somehow bypassed.

The name matters locally too, and more than it may seem. `FetchAndProcessFile.urlForBundledResource` searches the package's own bundle before the test bundle, so a fixture named like a production file is never read: the production copy is found first, the test silently asserts against live data, and a routine member edit turns the suite red. The `*MembersProvider` types request a club's real nickname and would hit exactly that, so tests load a Level 2 fixture through `Level2JsonReader.load` with the fixture's `…Test` nickname instead, and the `nickName` inside the fixture matches it.

One test reads production files (an exception). `LevelLoaderTest` has the production file set as its subject: `LevelLoader.loadAllLevels()` hardcodes `root_`, so it loads every production file. It asserts only what holds for any valid data (load order, no reported errors, nothing downgraded, names and towns stored with plain typography), never counts or who has which expertise. Keep it that way.

Freezing has a price: nothing in the suite notices when production gains a JSON field the fixtures lack. The weekly sweep covers that (see [Cross-repo checks](#cross-repo-checks)). It compares structure, not content, so it ignores a new member but fails when production uses a key path, such as `members[].optional.birthday`, that no fixture contains. The fix is to add the field to a fixture, re-check the counts the tests assert, and consider a test for the new field. If the field is merely in the wrong place, fix the production file instead.

Three known issues:

- **A test that installs the `ifDebugFatalError` spy needs the `.usesIfDebugFatalErrorSpy` trait.** The spy is process-global, so two such tests running at once can deinstall each other's spy, turning a deliberate `ifDebugFatalError` into a crash that takes down the whole suite. The trait runs those tests one at a time, while all other tests stay parallel. One gap remains ([#1](https://github.com/vdhamer/Photo-Club-Hub-Data/issues/1)): while a spy test runs, a real `ifDebugFatalError` from an unrelated test is recorded instead of stopping the run. So check for the expected message rather than for a message count. CI still runs `swift test --no-parallel`.
- **The Core Data concurrency trap is not armed here.** `-com.apple.CoreData.ConcurrencyDebug 1` traps cross-queue access to a private-queue context, and the iOS app arms it in its `.xctestplan`. Core Data reads that flag from the launch arguments *before* any test code runs, so a test cannot set it: `UserDefaults.standard.set(...)` reads back true and changes nothing. Nor can it be forwarded — `swift test` parses `-c` itself and rejects it, `xcrun xctest` rejects unrecognized arguments, and a shared Xcode scheme does not carry it for a package. `LoadOrderIndependenceTest` and `LanguageUpgradeInPlaceTest` are multi-context tests that ran with the trap armed while they lived in the app ([#11](https://github.com/vdhamer/Photo-Club-Hub-Data/issues/11)); here they run without it. Migrating to SwiftData ([#6](https://github.com/vdhamer/Photo-Club-Hub-Data/issues/6)) retires the question.
- **`.xcstrings` is not compiled by `swift build`.** `PhotoClubHubData.xcstrings` lands in the bundle raw, so localized lookups fall back to raw keys on the command line even though they work in Xcode. No current test depends on localized output — but a localization assertion would pass in Xcode and fail in CI, so avoid writing one.

## Cross-repo checks

`.github/workflows/weekly-sweep.yml` runs GitHub Actions every Monday at 06:17 UTC and checks things no single repository can check on its own. Today that is three jobs:

- `scripts/gate-and-stamp.sh` must be byte-identical in Photo-Club-Hub and Photo-Club-Hub-HTML. Both apps stamp their builds with two copies of the same script, but a repository cannot compare itself against a sibling — so the check lives here, in the one thing both apps depend on.
- Every JuiceBox `config.xml` (a web site index) referenced by a Level 2 file must be well-formed XML (`scripts/check-juicebox-galleries.py`).
- Every JSON key path the production files use must occur in some test fixture (`scripts/check-fixture-coverage.py`), so a new JSON field cannot ship unnoticed by the tests. See [Tests run against frozen data](#tests-run-against-frozen-data).

Nothing is added to the package or to its build. The jobs read only public repositories and websites, need no secrets, and are skipped in forks. A failed scheduled run emails the repository owner, which is how a red sweep gets noticed without anyone watching the Actions tab.

**The file is invisible in Xcode's Project Navigator.** Xcode hides dot-prefixed entries, and a package has no `.xcodeproj` in which to add a file reference — so `.github`, `.swiftlint.yml` and `.gitignore` are all maintained inside Photo Club Hub Data - but shown nowhere. Open it in Xcode using `xed .github/workflows/weekly-sweep.yml`, or (if you want) from an editor that supports YAML syntax highlighting.

A future new check is appended as a **sibling job**, never as an extra step of an existing one: steps stop at the first failure, which would hide every check after it. Candidates are listed at the bottom of the workflow; the one with a design behind it is [#24](https://github.com/vdhamer/Photo-Club-Hub-Data/issues/24).

## Technology stack

| Technology           | Description                 | Source |
| -------------------- | --------------------------- | ------ |
| [Core Data](https://developer.apple.com/documentation/coredata) | data storage framework | Apple |
| [SwiftyJSON/SwiftyJSON](https://github.com/SwiftyJSON/SwiftyJSON.git) | JSON parsing | Github |

## Contributing

Help is welcome. [CONTRIBUTING.md](.github/CONTRIBUTING.md) lists where to start and what differs in this repository.

## License

MIT — see [LICENSE.md](LICENSE.md).

[stable-version]: https://img.shields.io/github/v/release/vdhamer/Photo-Club-Hub-Data?style=plastic&color=violet
[version-url]: https://github.com/vdhamer/Photo-Club-Hub-Data/releases

[tests-shield]: https://img.shields.io/github/actions/workflow/status/vdhamer/Photo-Club-Hub-Data/tests.yml?style=plastic&label=tests
[tests-url]: https://github.com/vdhamer/Photo-Club-Hub-Data/actions/workflows/tests.yml

[contributors-shield]: https://img.shields.io/github/contributors/vdhamer/Photo-Club-Hub-Data?style=plastic
[contributors-url]: https://github.com/vdhamer/Photo-Club-Hub-Data/graphs/contributors

[issues-shield]: https://img.shields.io/github/issues/vdhamer/Photo-Club-Hub-Data?style=plastic
[issues-url]: https://github.com/vdhamer/Photo-Club-Hub-Data/issues

[discussions-shield]: https://img.shields.io/github/discussions/vdhamer/Photo-Club-Hub-Data?style=plastic&color=orange
[discussions-url]: https://github.com/vdhamer/Photo-Club-Hub-Data/discussions

[license-shield]: https://img.shields.io/github/license/vdhamer/Photo-Club-Hub-Data?style=plastic
[license-url]: https://github.com/vdhamer/Photo-Club-Hub-Data/blob/main/LICENSE.md
