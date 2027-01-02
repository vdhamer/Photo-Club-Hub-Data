TO-DO

* Data#8: drive Level 2 from Level 1 data, which deletes the fifteen-club list in `LevelLoader.loadAllLevel2Clubs`
* Data#1: make the test suite safe to run in parallel, so CI can drop `swift test --no-parallel`
* Consider a SwiftLint step in CI as well, so violations gate pull requests rather than only local builds
* Untested: to-many relationship conflicts under the merge policy (see Data#12)

---------------------------------------------------------------------------

### 3.12.0 (GitHub commit ???????) ??-12-2026

DATA

All mirrored in the iOS repo's live copy, which is what the apps load; the files here are the bundled fallback.

* `clubsNL01`, `clubsNL09` and `clubsNL17` (Level 1)
Four club names spell out "AFV" as "Algemene Foto Vereniging": De Pollen, Objectief, Blerick and het Motief. AFV Schagen already used the long form.

* `fcDenDungen` (Level 2)
All 11 members of Fotoclub Den Dungen get a `level3URL`: their own page on the club's site. Until now their portfolios opened the empty default page.

* `fcEricamera` and `ffcShot71` (Level 2)
Three more members get a working `level3URL` on their club's site: Edjoe Osinski (was the empty default page), Marie-Louise Gast (was a dead link) and Rita Dekkers (had none). Marie-Louise Gast's page is at `/jan-visser`, because Ericamera reuses the address of an earlier page. Edjoe Osinski and Rita Dekkers also get a `featuredImage`, which they lacked.

* `Persoonlijk16` (Level 2)
Ad van der Nat and Gilles de Rooij get a `level3URL` and a `featuredImage`, both from their own websites.

* `photographerImage` for 32 members (Level 2)
All 19 of `fgOirschot`, 10 of the 11 in `fcDenDungen`, and one each in `fcVeghel`, `fgWaalre` and `Persoonlijk16`. Each portrait comes from the member's own page, or from a members page that links it to that page.

* `fcBellusImago` (Level 2)
Three members added from the club's members page: René van Glabbeek, Thom de Vos and Tjakko Offenga.

* `level2URL` in the Dutch and Belgian club files (Level 1)
The placeholder addresses at `example.com` are gone for 635 clubs without a Level 2 file, and the 12 clubs with one now have its real address. Nothing fetches these addresses yet; this prepares for Data#8 and Data#9, where a club without `level2URL` has no Level 2 file.

* `clubsNL` and `clubsBE-` files (Level 1)
30 clubs and 2 status records added from a search of Facebook pages and groups (Data#134): 19 clubs in the Netherlands, none of them a Fotobond member, and 11 in Flanders. 27 are active; Fotoclub Wierden, Fotovrienden Vision (Brunssum) and Fotovrienden Gent carry `possiblyInactive`. All 30 have a `website`, often their Facebook page, and three also list a dead domain in `badWebsites`. 23 have a remark in English and Dutch. The status records are Fotokring Lyndacker (Heist-op-den-Berg, `possiblyInactive`) and Foto Collectief Heusden (`rejected`, an umbrella of the Heusden clubs). Adding records needs no data reset.

* `clubsNL01`, `clubsNL06`, `clubsNL14`, `clubsNL15`, `clubsNL17`, `clubsBE-WestVlaanderen` (Level 1)
6 active clubs added from the club list of the website builder Fotoclubsite.nl (fotoclubsite.nl/Platform/Clubs, 46 entries, Data#138): Fotoclub De Marner Kiek (Warfhuizen), Fotoclub Winssen, FC West Zeeuws-Vlaanderen (Waterlandkerkje), Fotoclub Klikkus (Tilburg), Fotoclub Vossenvuur (Brunssum) and Fotoclub Fotoflare (Zwevezele). None is a Fotobond member. All have a `website`; five have a remark in English and Dutch. FC West Zeeuws-Vlaanderen doesn't state where it meets, so its pin is at the Waterlandkerkje church where it exhibits. The other 40 entries were already present, or are test sites, empty placeholders, businesses or not photo clubs.

* `clubsLU` (Level 1, new), `root_` (Level 1)
Luxembourg is the third country: 38 records in one file without regions, included from `root_.level1.json` and bundled through `Package.swift` (Data#135). 31 are active clubs. 27 come from the club list of the Fédération Luxembourgeoise de la Photographie Artistique (FLPA, flpa.lu, page dated 25 Oct 2026). Four aren't on that list: Camera on t'Our (Clervaux), found through event listings, and Photo-Frënn Réimech (Remich), Mandiac Photoclub (Manternach) and the Luxembourg Streetphoto Collective, found through the company register and communes' lists of associations. The other seven records carry a logbook status so that they are recognized if they turn up again: one club that probably stopped (`possiblyInactive`), three dissolved associations (`inactive`) and three groups that aren't clubs (`rejected`: a film group, an open Meetup group and a photo studio). 23 active clubs have a website, found on their own domains, in their communes' lists of associations and on Facebook; FLPA lists none. 27 have a `maintainerEmail`: the address FLPA lists, or the club's own address where its site gives one. 22 have a remark in English and Dutch.

* `luSpecific` (Level 1, new key)
The 27 FLPA clubs in `clubsLU` carry `"luSpecific": { "flpaMember": true }` (Data#136). FLPA has no club numbers, so the key is a flag, and a club outside the FLPA leaves it out. No code in this package or the apps reads it yet; the review pages use it to color the Luxembourg pins. Both Level 1 guides in the iOS repo describe it.

* `fcVeghel`, `fegGemert`, `fgOirschot`, `fgWaalre`, `TemplateMax` (Level 2) and `TemplateMax` (Level 1)
Where a club's Level 1 and Level 2 files disagreed, they now hold the same values (Data#122). The four real clubs' Level 2 remarks take the shorter Level 1 text, so users now see that text. The template club gets one website, Wikipedia link and remark in both files. Mariet's website in `fgWaalre` becomes `https://www.m3w.nl`, as in `fgDeGender`.

API

* __`MemberPortfolio.roleDescriptionOfClubTown(language:)` is renamed `roleWithinClubDescription(language:)` (Data#141).__
The string describes the photographer's role within one club, which the club's name and town identify, as in "Lid van Fotogroep de Gender (Eindhoven)". It doesn't describe the club or the town. Behavior is unchanged. Removing a public name is strictly speaking a MAJOR change, but the only current consumers are the two apps, and each changes its callers when it resolves this release: the iOS app's two in `MemberPortfolioRow.swift` and `DualImageWithCaptionAndControls.swift`, and the HTML app's one in `ExpertisePage.swift`. So it is treated as MINOR, as Data#39 and Data#99 were in 3.9.0.

* __The localized names of `MemberRole`, `MemberStatus` and `OrganizationStatus` are renamed after their language, not their caller (Data#142).__
`displayNameForAppUI` becomes `displayNameInUILanguage`, and `displayNameForHTML(languageBundle:)` becomes `displayName(language:)`, which takes a `Language` and finds that language's bundle itself. The names don't change. The bundle variant is no longer public. Treated as MINOR, as with Data#141. Each app changes its callers when it resolves this release. In the iOS app these are `PhotographersTextInfo.swift`, `RoleIconView.swift` (twice), `MapsViewInfo.swift`, `MemberListSectionHeader.swift`, the test `InactiveTraitTest.swift` (twice, once in a comment) and a comment in `MapMarkerAppearance.swift`. In the HTML app they are three calls in `Members+makeMemberRow.swift` and one in `ExpertisePage.swift`, which then pass the page's `Language` instead of a bundle.

* __`MemberRolesAndStatus.roles` and `.status` hold plain `Bool` values instead of `Bool?`.__
A missing key still means that the file doesn't say. Looking up a key now gives a `Bool?` instead of a `Bool??`, so the package no longer needs force unwraps to read it.

BEHAVIOR

* __The role line marks a club that is (possibly) no longer active (Data#115).__
`MemberPortfolio.roleWithinClubDescription(language:)` puts "former" before the name of an `inactive` organization and "former (?)" before a `possiblyInactive` one, in Dutch "voormalig" and "voormalig (?)": "Secretary and member of former (?) Fotogroep Voorbeeld (Utrecht)". The prefix goes before the club, because the iOS People tab truncates its two-line caption in the middle, and text added at the end would push the club name out of sight. The same line appears on the iOS Clubs tab, whose section header already shows the status, and on the website's Expertise pages. Active and out-of-scope organizations get no prefix. The apps need no code change. Today no flagged club has members, so nothing visible changes yet.

* __No nested parentheses when the town has its own (Data#118).__
When the town after a club's name ends in a part in parentheses, which Apple's geocoder adds to towns that share a name, `Organization.fullNameLocalizedTown(for:)` drops those parentheses and keeps the text: "Shooters Fotoclub (Beuningen Gld)", not "Shooters Fotoclub (Beuningen (Gld))". This shows in the iOS Clubs tab headers and in the role line, so also in the People tab captions and on the website's Expertise pages. A town shown on its own keeps Apple's form, and so does `fullNameTown`, the Clubs tab's section identity. The apps need no code change.

* __`OrganizationStatus.rejected` has a label: "Out of scope", in Dutch "Buiten scope" (Data#128).__
`displayNameInUILanguage` and `displayName(language:)`, called `displayNameForAppUI` and `displayNameForHTML(languageBundle:)` until Data#142, returned `nil` for it, because out-of-scope organizations never reached a screen. Since vdhamer/Photo-Club-Hub#914 a Settings switch shows them on the iOS Maps and Clubs tabs, and the label explains their muted marker. Only `.active` still returns `nil`. The iOS app's `InactiveTraitTest` assumes that only inactive statuses have a label, so it needs updating when the app resolves this release.

* __Loading the same JSON again saves nothing (Data#122).__
Two causes made every launch save data that hadn't changed, and the app merged each save into its viewContext on the main thread (vdhamer/Photo-Club-Hub#905). `MemberPortfolio` rewrote every membership with its old values, because its update helpers took the properties `inout`, which always calls the setter. And for a club with a Level 2 file, Level 1 wrote its website, Wikipedia link and remarks, and the club's Level 2 loader then wrote its own back. Now each field that both levels can supply (website, Wikipedia link, `maintainerEmail`, Fotobond number, coordinates, and each remark per language) records which level its value came from. A higher level wins, so Level 2 still beats Level 1: once its file supplies a field, Level 1 leaves that field alone, and a Debug build stops if the two files disagree, so that they are made to agree. It compares them once Level 2 has loaded, and lists all differences in one message. A field that only Level 1 supplies stays Level 1's, so an edit in the Level 1 file still arrives. If the file that the value came from no longer supplies it, the field is cleared and its data source level becomes -1, so the next file that supplies it writes it again (Data#143). If Level 2 drops a field that Level 1 also supplies, Level 1's value arrives on the next launch. Coordinates then become 0,0, as on a new install, so that a pin on Null Island shows that a file lacks them. A remark is deleted, and the setter of `Organization.fotobondClubNumber` now accepts nil, because it ignored that and so kept the number.

* __A Level 1 record without coordinates stops a Debug build (Data#143).__
It used to load silently, with its pin at 0,0. A Release build still does that. A missing `latitude` or `longitude` counts as no coordinates, as it already did in a Level 2 file.

MODEL

* __Model version `Photo_Club_Hub_3_12_0`: records which level supplied each field that both Level 1 and Level 2 can supply (Data#122).__
`Organization` gets the `Integer 16` attributes `organizationWebsiteDataSourceLevel`, `wikipediaDataSourceLevel`, `maintainerEmailDataSourceLevel`, `fotobondClubNumberDataSourceLevel` and `coordinatesDataSourceLevel`, and `LocalizedRemark` gets `dataSourceLevel`, each holding a `DataSourceLevel` raw value. They are non-optional with default -1 (no file has supplied the field yet; 0 would mean Level 0), so a lightweight migration needs no data reset, and the first load after it sets each one once. `CoreDataMigrationTest` checks the defaults.

* __`LogEntry.originalDataSourceLevel` is renamed `originatingDataSourceLevel` (Data#143).__
It holds the level whose file the entry comes from, and never changes. The new `<field>DataSourceLevel` attributes hold the level that supplied a field's current value, and can change. The stored values carry over in the same lightweight migration, through a renaming identifier, which `CoreDataMigrationTest` checks. The computed property `LogEntry.dataSourceLevel` is removed, because its name would now suggest the other kind. Treated as MINOR, as with Data#141: neither app uses either name.

TESTS

* `OrganizationStatusTest` expects the new label in English and Dutch.
* `OrganizationStatusTest` reads the labels through `displayName(language:)`, so it also covers how that function finds the language's bundle.
* `MemberPortfolioRolesTests` checks the prefix for inactive and possibly inactive clubs, in English, Dutch and the system language, and its absence for active and out-of-scope clubs.
* `OrganizationTest` checks that a town's final parenthesized qualifier is flattened, and that other parentheses are left as they are.
* New fixture `luSpecificTest.level1.json` (Level 1) contains the `luSpecific` key path, so `scripts/check-fixture-coverage.py` stays green. No test reads it yet.
* New `SecondLoadSavesNothingTest` loads Level 0, Level 1 and three Level 2 fixtures twice into one store, and fails if the second load saves anything, naming each object and which field changed.
* New `DataSourceLevelTest` follows one club through a sequence of loads. A Level 1 website that differs from Level 2's stops a Debug build and leaves Level 2's value alone, a Level 1 edit arrives when the Level 2 file has no website, Levels 0 and 3 follow the same comparison, and neither the same edit in both files nor another spelling of the website counts as a difference. A website that the Level 2 file drops is cleared, and Level 1's value arrives one launch later. When Level 1 lists Level 2's website as bad and has another one, that one arrives in the same load. Dropped coordinates become (0,0), whichever of the two levels supplied them, and a dropped remark is deleted.
* New `OverruledValuesTest` checks when a Debug build stops, for all shared fields, remarks included. It stores older Level 2 values, and then loads a Level 1 and a Level 2 fixture that agree with each other.
* `LevelLoaderTest` now also checks that every Level 1 loader saves before any Level 2 loader does, and that a load pass ends by comparing the two levels.
* New `Level1CoordinatesTest`, with the new fixture `coordinatesMissingTest.level1.json`, checks Level 1 records without `coordinates` or without a `longitude`.
* `Level2JsonReaderTest` now also checks that a Level 2 file can supply every field that it shares with Level 1: the website, the Wikipedia link, `maintainerEmail`, the Fotobond number, the coordinates and the remarks.
* `CoreDataMigrationTest` checks the defaults of the new attributes, and that a renamed one keeps its value.
* The trait `.usesIfDebugFatalErrorSpy` now installs and removes the spy itself, and a test gets it from `UsesIfDebugFatalErrorSpy.spy` (Data#145). Until now 36 tests each did that in three lines, and nothing checked that they also had the trait.
* Fixtures `clubTemplatesTest.level1.json`, `TemplateMaxTest.level2.json` and `fgWaalreTest.level2.json` now agree with each other: the template club's nickname, website, Wikipedia link and remarks, and Mariet's website. `Level1JsonReaderTest` looks the template club up by its new nickname, `TemplateMaxTest`.

DOCUMENTATION

* __New `Documentation/MergingLevels.md` explains how Level 1 and Level 2 are merged (Data#143).__
It follows one sample website through seven launches of the app. The README.md file keeps a summary, and now also explains that the JSON files are the source of truth and Core Data serves as a cache.

---------------------------------------------------------------------------

### 3.11.3 (GitHub commit 435ec2c) 13-12-2026

BEHAVIOR

* __Data reset for iOS 3.0.6, from build 4671.__
`Settings.userDefaultsKey` becomes `dataResetPending306b4671`, which matches the toggle in the app's `Settings.bundle`, so the app deletes its stored data once and reloads it. Four clubs were renamed in the live JSON after 3.11.2 ("AFV" is now "Algemene Foto Vereniging"), and without a reset they can show twice, under their old and new names.

This patch is 3.11.2 plus this change. The model version stays `Photo_Club_Hub_3_11_2`, because the model doesn't change.

---------------------------------------------------------------------------

### 3.11.2 (GitHub commit fbd3352) 10-12-2026

DATA

All mirrored in the iOS repo's live copy, which is what the apps load; the files here are the bundled fallback.

* `clubsNL01`, `clubsNL03` to `clubsNL12`, `clubsNL14`, `clubsNL15` and `clubsNL17` (Level 1)
40 Dutch clubs added, none of them a Fotobond member club, of which 32 are active. The other 8 have a log entry whose `"status"` is `"possiblyInactive"` (2) or `"rejected"` (6); the rejected ones are recorded so that the club-list generator and later searches recognize them. Most came from a cloud search whose pins, websites and remarks were checked locally against each club's own site. Fotogroep Haarlem gets a new remark, and AV Club Kennemerland, which meets at the same venue, a pin 0.0001 degree away from it (Project#30).

* `clubsNL01` to `clubsNL17`, the six `clubsBE` files, `museumsAU`, `museumsGB`, `museumsNL` and `museumsUS` (Level 1)
Every `remark` text is now at most 120 characters, so that it fits the two lines the iOS app's Maps tab reserves for it. 361 texts in 26 files were shortened, both `EN` and `NL`; only the `value` strings changed. Long ones mostly lost venue details, schedules and second examples; quotes were paraphrased, and one ethics rule was dropped. The new remarks of this release also got shorter, and most of them lost their log entries, which only explained how they were found; that belongs in the issue (Project#30). The legacy `root.level1.json` was left alone.

PERFORMANCE

* __`containsWordUsingNLP(targetWord:)` reuses one shared `NLTokenizer` instead of creating one per call.__
Its result is unchanged. Creating the tokenizer took 44% of the main thread during a reload with text in the iOS Maps search field, because `fullNameTown` calls this for every organization whose name contains its town, on every redraw (vdhamer/Photo-Club-Hub#901). Calls now take turns through a lock, held for one short string at a time, because the tokenizer is not thread-safe and the loaders also read `fullNameTown` on background contexts. The lock is Swift's `Mutex` on iOS 18 and macOS 15, and `OSAllocatedUnfairLock` on iOS 17 and macOS 14. On a Mac a call takes about a tenth of the time it did; the effect in the apps is still to be measured (Data#130).

MODEL

* __Model version `Photo_Club_Hub_3_11_2`, identical to `3_11_1`.__
Only the version number moves, so stores migrate without a data reset.

TESTS

* `StringContainsWordUsingNLPTest` checks six cases one after another, which catches state carried over between calls of the shared tokenizer, then 600 times in parallel. The suite passes on macOS 27, which takes the `Mutex` path, and on an iOS 17.5 simulator, which takes `OSAllocatedUnfairLock`.

---------------------------------------------------------------------------

### 3.11.1 (GitHub commit 1562d00) 07-12-2026

BEHAVIOR

* __Reloading unchanged Level 1 data no longer saves every organization without a `maintainerEmail`.__
A Level 1 record without the key passes `""`, which is stored as `nil`. `Organization.update` compared that `""` with the stored `nil`, assigned it again, and so saved the organization without changing any value. That is nearly every organization: in the HTML app, a reload of the live JSON saved 708 of 710 organizations, and 9 with a first version of this fix, which still let Level 1 clear an address that only Level 2 supplies. Each save is merged into the iOS app's `viewContext`, where an unlocked map then redoes all its markers (vdhamer/Photo-Club-Hub#906). An empty `maintainerEmail` is now treated like a missing one: it leaves a stored address alone. A club whose address is only in its Level 2 file therefore no longer has it cleared by Level 1 and restored by Level 2 on every load. Removing a stored address takes a data reset until Data#32. Two tests in `OrganizationFindCreateUpdateTest` count the saves: a reload without an address saves nothing, and `""` leaves a stored address alone (Data#123).

MODEL

* __Model version `Photo_Club_Hub_3_11_1`, identical to `3_11_0`.__
Only the version number moves, so stores migrate without a data reset.

---------------------------------------------------------------------------

### 3.11.0 (GitHub commit 9bd5aa5) 06-12-2026

DATA

All mirrored in the iOS repo's live copy, which is what the apps load; the files here are the bundled fallback.

* `clubsBE-Brussel`, `clubsBE-Limburg`, `clubsBE-OostVlaanderen`, `clubsBE-VlaamsBrabant`, `clubsBE-WestVlaanderen` (new), `clubsBE-Antwerpen` and `clubsBE` (Level 1)
163 Belgian clubs added, of which 148 are active. `clubsBE` now holds only includes, one file per province plus Brussels. The 4 clubs it still held and 6 clubs in `clubsBE-Antwerpen` that are outside that province moved to the file of their own province. `Package.swift` lists the five new files (Data#110, Data#120).

* `clubsNL03` to `clubsNL06`, `clubsNL08`, `clubsNL10`, `clubsNL11` and `clubsNL15` to `clubsNL17` (Level 1)
29 Dutch clubs added, of which 11 are active. The other 18 have a log entry whose `"status"` is `"possiblyInactive"` (13), `"inactive"` (3) or `"rejected"` (2). One of them, Fotocollectief ISO 2016 (Den Bosch), returns after being removed in iOS 3.0.4 (Data#91, Data#94).

* `fgDeGender` (Level 2)
One member's website removed at their request. An existing install keeps the stored address until it reloads its data.

* `TemplateMin`, `TemplateMax` and `TemplateOutlaws` (Level 1)
The six template organizations get `"isTemplate": true`, in their `optional` section: the three template clubs, the Outlaws, and the two template museums. Released apps ignore the key, so they keep showing these organizations (Data#111).

API

* __New `OrganizationTrait`, with `standard`, `inactive`, `template` and `rejected`, and the predicates `Organization.predicate(including:)` and `MemberPortfolio.organizationPredicate(including:)`.__
An app passes the set of traits corresponding to its switch settings. A given organization matches if it has at least one of them (as with the member switches), so switching on a trait can only add organizations. `standard` means active and not a template, so it combines with no other trait. `inactive` and `rejected` come from the one status field, so they exclude each other, and each can combine only with `template`. An empty set matches nothing. Apps pass a set rather than an `NSPredicate` because a set is `Sendable` (Data#111).

* __`Organization.count(context:organizationTypeE:including:)` replaces `count(context:organizationTypeE:)`.__
It counts the organizations of one type that have at least one of `traits`, so that an on-screen count matches the list the switches show. The switch for the type itself doesn't apply: the iOS README says how many clubs there are, even when clubs are switched off. There is no default for `traits`, because which traits an app shows at first is up to the app. Requiring the argument is officially a MAJOR update, but the only consumers are the two apps: the iOS app changes its one caller, `ReadmeSectionOnFeaturesAndTips.swift`, in the commit that resolves this release (vdhamer/Photo-Club-Hub#900), and the HTML app doesn't call it. So it is treated as MINOR here.

* __New `PhotographerExpertise.inScopeFetchRequest(expertiseID:)`, moved here from the HTML app.__
It fetches the links of an expertise to the photographers with at least one membership of a club that isn't rejected, so a count made with it (`count(for:)`) matches the photographers an app lists. The HTML app has used it since HTML#279 and deletes its own copy in the commit that resolves this release, because with both copies the call is ambiguous and doesn't compile. The iOS People tab footnote switches to it in vdhamer/Photo-Club-Hub#912. Unlike the HTML copy, it puts the ID in canonical case, as `count(context:expertiseID:)` does (Data#124).

BEHAVIOR

* __A Level 1 record may hold `"isTemplate": true` in its `optional` section.__
It marks an imaginary organization that maintainers copy to start a file of their own. An absent key means false, so removing it clears the flag on the next load. Only Level 1 sets the flag; a Level 2 load leaves it alone. An `isTemplate` that isn't a JSON boolean, or one in a Level 2 file, stops a Debug build; a Release build reads the first as false and ignores the second. Because maintainers may start a file by copying `TemplateMin` or `TemplateMax`, the key should only appear in a file named `Template*.level1.json`. Elsewhere it stops a Debug build, and a Release build reads it as false, so a flag left in a copy can't hide real clubs. The daily `JSON in sync` workflow also fails on it, in either copy of the JSON file set (Data#111).

PERFORMANCE

* __`containsWordUsingNLP(targetWord:)` returns `false` without creating an `NLTokenizer` when the string doesn't contain the word at all.__
Its result is unchanged. Most organization names don't contain their town, so `fullNameTown` and `fullNameLocalizedTown(for:)` now mostly skip the tokenizer, which took about four fifths of the time of the iOS Maps search filter (vdhamer/Photo-Club-Hub#901, Data#113).

MODEL

* __Model version `Photo_Club_Hub_3_11_0`: introduces a new Boolean `isTemplate` on `Organization`.__
Opened as a copy of `3_10_0`. `isTemplate` is non-optional with default `NO`, so a lightweight migration makes every organization a non-template until the next load sets the flag from Level 1. No data reset is needed. `CoreDataMigrationTest` checks the default.

TESTS

* `OrganizationStatusTest` skips its check of the Dutch labels when the build has no compiled String Catalog, as on the GitHub runner.

* `Level1TemplateTest` checks that `isTemplate` is read for clubs and museums, unchanged by a later Level 2 load, cleared when the key is removed, and stops a Debug build when it isn't a boolean or sits in a file not named `Template*`. `OrganizationTraitTest` checks all 16 sets of traits against every combination of status and `isTemplate`, for both predicates and for `count`. New fixtures: `TemplateFlagTest`, `TemplateFlagChangedTest`, `TemplateFlagBadTest` and `misplacedTemplateTest` (Level 1), and `templateClubTest` (Level 2).

* `StringContainsWordUsingNLPTest` adds a club name without its town, and one where the town occurs only inside a longer word ("Waalre" in "Fotogroep Waalrestraat").

* `PhotographerExpertiseTest` checks `inScopeFetchRequest` for a member of a club of each status, for a member of both a rejected and an active club, and for an ID given in another case. It also checks that `count(for:)` agrees with a fetch.

---------------------------------------------------------------------------

### 3.10.1 (GitHub commit e6be664) 24-11-2026

DATA

All mirrored in the iOS repo's live copy, which is what the apps load; the files here are the bundled fallback.

* `templates.level1.json` replaces `clubTemplates.level1.json` and is now part of the `root_` tree.
It holds no organizations of its own, only includes: `TemplateMin.level1.json`, `TemplateMax.level1.json` and the new `TemplateOutlaws.level1.json`. So the files that maintainers copy to start a file are also loaded as live data (vdhamer/Photo-Club-Hub#690).

* `TemplateOutlaws.level1.json`
*Template Gang of Outlaws* (Gibsland, Louisiana, `TemplateOutlaws`), whose log entry says `"rejected"`. This lets the apps be checked, on real data, to never show a rejected organization.

* `TemplateOutlaws.level2.json`
Three fictitious members: Bonnie and Clyde Outlaw belong only to the rejected organization, and Mike Blaak is also a member of the TemplateMax club.

* `TemplateMin.level1.json`
Now bundled, as `TemplateMax.level1.json` already was. Lost its second club, so it holds only TemplateMin.

* `TemplateMax.level1.json`
The second club is now *Template Club That Stopped* (Gibsland, `TemplateStopped`), and the real Fotografiska New York is replaced by the fictitious *Template Photo Gallery* (Gibsland, `TemplateGallery`). *Template Museum That Closed* moves from "Example Town" in the Netherlands to Gibsland as well. Now that the file is loaded, every organization in it has to be made up.

* `TemplateMin.level2.json`, `TemplateMax.level2.json`, and the Level 1 entries of both clubs
`level2URL` now points at the real file in the iOS repo instead of an example address.

BEHAVIOR

* __One more Level 2 loader, for `TemplateOutlaws`.__
`TemplateOutlawsMembersProvider` is `internal`, unlike the other providers, so this release adds no public API. Data#8 removes it with the others.

---------------------------------------------------------------------------

### 3.10.0 (GitHub commit 558310e) 23-11-2026

DATA

Both files are mirrored in the iOS repo's live copy, which is what the apps currently load; the files here are the bundled fallback.

* `clubsBE-Antwerpen.level1.json`
The three clubs flagged in 3.9.0 now say how sure that is: Fotoclub Morgana is `"inactive"`, because the Belgian company register (KBO) confirms its vzw is in liquidation, and Fotoclub Fogika and Fotokring Krysto are `"possiblyInactive"` (Data#116) because we don't have conclusive evidence, but believe they are no longer active.

* `TemplateMax.level1.json`
Its logbooks use `"status"`: the template club was assumed stopped (`"possiblyInactive"`) and came back (`"active"`), and the Leica club and the closed museum are `"inactive"`. This file still isn't loaded by the apps (Data#8).

API

* __New `OrganizationStatus`, with `rejected`, `active`, `inactive` and `possiblyInactive`, replaces the `isFormerOrganization` booleans.__
The raw values are the JSON values. `displayNameForAppUI` and `displayNameForHTML(languageBundle:)` give "No longer active" / "Niet meer actief" and "May no longer be active" / "Mogelijk niet meer actief", and `nil` for the other two, which have no label. `Organization.status` replaces `Organization.isFormerOrganization`, and `LogEntry.status` (`nil` when the entry has no usable `"status"`) replaces `LogEntry.isFormerOrganization` (Data#116).

* __New `Organization.activePredicate` and `Organization.inScopePredicate`, and `MemberPortfolio.activeOrganizationPredicate` and `MemberPortfolio.inScopeOrganizationPredicate`.__
They replace `Organization.currentPredicate` and `MemberPortfolio.currentOrganizationPredicate`. The `active` pair matches what the apps show by default; the `inScope` pair matches everything except `rejected`, which is what the iOS setting "Show inactive organizations" shows (vdhamer/Photo-Club-Hub#891, vdhamer/Photo-Club-Hub#892). `Organization.count(context:organizationTypeE:)` counts `active` organizations only, as it counted non-former ones before.

Removing `isFormerOrganization`, `currentPredicate` and `currentOrganizationPredicate` is strictly MAJOR, but the only consumers are the two apps: the iOS app changes its callers in the commit that resolves this release (vdhamer/Photo-Club-Hub#896), and the HTML app calls none of them. So it is treated as MINOR, as for Data#39 and Data#99 in 3.9.0.

BEHAVIOR

* __A log entry's `"status"` replaces `isFormerClub` and `isFormerMuseum`.__
A Level 1 log entry may hold `"status"` with one of the four values. The last entry that has it decides; without one, the organization is `active`, and an entry with `"active"` brings it back. Array order is still the only order. The booleans could not say whether a stop was confirmed, and had to serve for records that never were a club (Data#94). They are dropped rather than kept as aliases, because no released app read them: iOS 3.0.4 ignores the logbook, and iOS 3.0.5 is the first app that reads the key (Data#116).

* __More bad data stops a Debug build.__
A Release build keeps the entry and ignores its status. New cases:
  * A leftover `isFormerClub` or `isFormerMuseum`, so a stale record is noticed.
  * A `"status"` that isn't a string, such as `true`.
  * A `"status"` that isn't one of the four values.

MODEL

* __Model version `Photo_Club_Hub_3_10_0`: a `status_` string replaces `isFormerOrganization` on `Organization` and `LogEntry`.__
`Organization.status_` is a non-optional String with default `"active"`, and `LogEntry.status_` an optional String, `nil` when the entry has no usable `"status"`. Both hold the raw value, so the stores and the predicates read as the JSON does. The Booleans `isFormerOrganization` and `isFormerOrganization_` are removed. The type changes, so these are new attributes rather than renames: a lightweight migration drops the old values and makes every organization `active` until the next load sets its status from Level 1. No data reset is needed. `CoreDataMigrationTest` checks the default.

---------------------------------------------------------------------------

### 3.9.0 (GitHub commit 28a45ec) 21-11-2026

DATA

All changes below are mirrored identically in the iOS repo's live copy, which is what the apps load; the files here are the bundled fallback.

* `museumsCN.level1.json`
Fotografiska Shanghai and the Lianzhou Museum of Photography held each other's coordinates; swapped back. The Lianzhou remark (EN and NL) no longer blames the coordinates; its website still doesn't respond, which a new `logbook` entry records, without listing it in `badWebsites` because it may only be unreachable from outside China. Coordinates and a log entry only, so this needs no data reset of its own: both museums are geocoded again because their coordinates changed (Data#98).

* `clubsNL03`, `clubsNL05`, `clubsNL06`, `clubsNL16`, `museums`, `museumsDE`, `museumsNL` (Level 1) and `fgOirschot` (Level 2)
30 values now use plain typography: 28 remarks lose their curly quotes, curly apostrophes and no-break spaces, the nickname "Witte’s Museum" loses its curly apostrophe (and is then renamed, see below), and the MOMus Wikipedia URL writes its en dash percent-encoded (`MOMus%E2%80%93Thessaloniki…`, same page). The package normalizes when loading anyway (see BEHAVIOR), but the review-page scripts in Photo-Club-Hub-Project read these files directly, and website visitors search what they show with the browser's Find. None of these values is part of an identity, so this is safe for apps without the data reset. Left alone: the four organization names that still hold a curly apostrophe or en dash, because iOS 3.0.4 and older would show a straightened name as a duplicate (Data#101), and `root.level1.json` (Data#45). A new `LevelLoaderTest` check reads every production file directly and fails on any typographic character outside those two exceptions (Data#100).

* `museums`, `museumsAU`, `museumsCN`, `museumsDE`, `museumsGB`, `museumsJP`, `museumsNL`, `museumsUS` and `TemplateMax` (Level 1)
35 museum nicknames renamed to plain identifiers: spaces and slashes became `_`, `&` became `and`, accents became plain letters and apostrophes were dropped, so "V&A London" is now `VandA_London`, "F/M Vrijthof" `FM_Vrijthof` and "土門拳記念館" `KenDomon_Sakata`. A nickname now uses only ASCII letters, digits and `_`, for clubs and museums alike, because a club's nickname is its Level 2 file name, part of its default vdhamer.com URL and of the website's members-page path. Every club already complied. Nothing reads a museum's nickname, and every load overwrites it, so no data reset is needed. `root.level1.json` is unchanged (Data#45). The iOS README (EN and NL) states the rule, and a new `LevelLoaderTest` test fails on any production nickname that breaks it (Data#102).

* `clubsNL02`, `clubsNL10`, `clubsNL12`, `clubsNL16` and `root.level1.json` (Level 1)
Four club names lose an abbreviation in parentheses, which reads as a wrong town where the apps show "name (town)": (AFO), (FoHa), (DOF) and (IVN). A name is part of an organization's identity, so iOS 3.0.4 and older show each of these clubs twice until they run 3.0.5 and its data reset; pre-2.9.0 versions, which read `root.level1.json`, keep Kiek Nauw twice. Unlike Data#101, not held back.

* `clubsBE-Antwerpen` (new, Level 1) and `clubsBE` (Level 1)
The member clubs of Fotogroep Antwerpen, the photo club federation for the province of Antwerp, in a new file that `clubsBE` includes: 61 clubs, of which 58 are new. The other 3 moved there unchanged from `clubsBE`: CreaFoto, Fauna Flora Fotoclub Schoten and Fotokring FIDIFOK (FIDIFOK is new to the bundled copy, which didn't have it yet). 6 of the clubs are outside the province but belong to the federation, and 3 are flagged as possibly stopped. A move doesn't change a club's identity, so no data reset is needed. `Package.swift` lists the new file (Data#105).

API

* __`MemberPortfolio.roleDescriptionOfClubTown` now takes a `Language`, and only that.__
The string "Member of Fotogroep Argus ('s-Hertogenbosch)" now shows the club's town the way the iOS Clubs tab section headers do, through `Organization.fullNameLocalizedTown(for:)`, so a member row can no longer read "(Den Bosch)" under a header reading "('s-Hertogenbosch)". `roleDescriptionOfClubTown(language:)` is now the only form: the parameterless property and `roleDescriptionOfClubTown(languageBundle:)` are gone. The one `language` sets both the words, from that language's `.lproj` in this package, and the town, so the two can't disagree. `language` has no default value, so no caller gets the stored town by forgetting it; passing `nil` gives the words in the system's choice of language and the stored town, as before. Removing public API is strictly MAJOR, but the only consumers are the two apps, and each changes its callers when it resolves this release: the iOS app's two in vdhamer/Photo-Club-Hub#890, which pass the same `Language` as the section headers, and the HTML app's one in `ExpertisePage.swift`, which passes `Language.find(context:isoCode:)` for the page's language and no longer builds the bundle itself. So it is treated as MINOR on the same reasoning as Data#19, Data#26, Data#28 and Data#40. The string no longer traps on a row deleted while the list animates (vdhamer/Photo-Club-Hub#802): it reads `organization_` and `photographer_` directly, and a row without a club gets the role description alone (Data#99).

* __New `String.normalizedTypography`.__
Replaces typographic apostrophes and single quotes (’ ‘ ‚ ʼ ‹ ›, and a stand-alone acute accent ´, a common mistyping as in "foto´s"), double quotes (“ ” „ « »), hyphens and dashes (‐ ‑ – — −) and no-break spaces by the plain characters a user can type directly. The package uses it for what it stores (see BEHAVIOR); an app uses it on search text, so that "’s-Hertogenbosch" typed with the iOS keyboard's Smart Punctuation finds "'s-Hertogenbosch" (Data#100).

* __`Organization.removeOrganization` and `MemberPortfolio.removeMember` are renamed `obsolete`, and so are the matching `findCreateUpdate` parameters.__
`Organization.findCreateUpdate(…, removeOrganization:)` and `MemberPortfolio.findCreateUpdate(…, removeMember:)` now take `obsolete:`. Removing public names is strictly MAJOR, but as with Data#99 the only consumers are the two apps: the HTML app uses neither, and the iOS app changes its two calls in `MapsViewMap.swift` (preview data) when it resolves this release. So it is treated as MINOR (Data#39).

* __New `LevelLoader.newerPackageRequest` and `NewerPackageRequest`.__
After `loadAllLevels` returns, `LevelLoader.newerPackageRequest` gives the highest Data package version that a Level 1 file of that pass asked for, above this build's: the `minimumVersion` as provided, and the `fileName` of a file that asked for it (if several did, the one whose file name comes first alphabetically). It is `nil` when no file asked. Additive, so MINOR. The apps read it to tell users or the maintainer to update; see the `minimumDataPackageVersion` entry below (Data#107).

BEHAVIOR

* __Organization names and towns, and Apple's towns and countries, are stored with plain typography.__
Some Level 1 names accidentally held a curly apostrophe or an en dash ("Dia- en Fotoclub ’s-Gravenzande", "The Photographers’ Gallery", "MOMus–Thessaloniki Museum of Photography"), and Apple's geocoder writes "'s‑Hertogenbosch" with a non-breaking hyphen. Searches with plain text missed these, and "Dia- en Fotoclub ’s-Gravenzande" got a redundant "('s-Gravenzande)" suffix because its town is written with a plain apostrophe. `OrganizationID.init` now normalizes `fullName` and `town`, so every lookup and every new organization uses the plain form, whichever file supplies it (Level 1, a Level 2 `idPlus` or a hardcoded provider). `OrganizationID.fullName` and `.town` are now `let`. The `Organization.fullName` and `.town` setters normalize too, and so does `LocalizedAddressFields.init`. So the JSON may keep its typographic spelling. Users now see these names with straight apostrophes and hyphens. URLs are not normalized, because a URL must stay exact: the MOMus Wikipedia link contains an en dash (Data#100).

* __Nicknames and remarks are stored with plain typography too.__
A nickname is a lookup key (`Organization.find(nickname:)`), must match between a club's Level 1 and Level 2 files, and ends up in the default vdhamer.com URL, while hand-typed or pasted JSON wrote "Witte’s Museum". `OrganizationIdPlus.init` normalizes `nickname`, which is now a `let`, and so do the `Organization.nickName` setter and the `find(nickname:)` argument. Remarks lose their curly quotes and no-break spaces: the iOS app doesn't search them, but a website visitor searches them with the browser's Find, which can't be relied on to match "Foto’s" when they type "Foto's". `LocalizedRemark.findCreateUpdate` normalizes before comparing, so an unchanged remark still isn't an update. Neither field is part of an identity, and both are overwritten on every load, so neither needs the data reset below (Data#100).

* __Photographer names are stored with plain typography too.__
`PersonName` already straightened apostrophes in the infix and family name. It now applies `normalizedTypography` to all three parts, including the given name, so "Jean‑Pierre" with a non-breaking hyphen, "D’Arcy" or "Haaren – van de Kaa" with an en dash arrive as "Jean-Pierre", "D'Arcy" and "Haaren-van de Kaa". The name is the key a `Photographer` is looked up by, so two typographic forms of one name would otherwise be two people. No production name holds these characters today, so no stored photographer changes; this closes the gap before one does, while the data reset below covers it anyway. The given name is now also trimmed, as the infix and family name already were, so "Jan " and "Jan" are one person; none of the 220 member entries in the current Level 2 files has a padded name part. The iOS People tab's search should normalize its search text the same way (Data#100).

* __An edited club or museum remark now shows up in apps that already had the old text.__
`LocalizedRemark.findCreateUpdate` only updated a stored remark whose text was unchanged; a changed text inserted a second row instead. The uniqueness constraint (`organization_` + `language_`) caught it on save, and the loader's `mergeByPropertyStoreTrump` kept the stored text, so no duplicate appeared but the edit never reached an existing install without a data reset. The existing row is now always updated in place, and an unchanged remark still isn't an update. A new test loads two texts with the loader's own context setup and expects the second (Data#103).

* __`Organization.level2URL` checks for a museum before building a URL.__
It used to build the default `https://www.vdhamer.com/<nickName>/index.html` first and only then return `nil` for a museum, so a museum nickname with a space or slash went through `URL(string:)` for nothing; that only worked because iOS 17 and later percent-encode such characters. The museum check now comes first. For clubs nothing changes. The error for a bad default URL now names the nickname instead of always printing "nil" (Data#102).

* __Data reset.__
Normalizing changes the identity (`fullName` + `town`) of the organizations above, which would otherwise leave a duplicate of each on every device. `Settings.userDefaultsKey` is now `dataResetPending305b4670`, for iOS 3.0.5 build 4670, and `dataResetPending304b4669` joins `prevUserDefaultsKeys`. The iOS app's `Settings.bundle/Root.plist` toggle must use the same id (Data#100).

* __A Level 1 file name may contain dots.__
`afd16.NL.clubs.level1.json` is now a valid name, whose `fileName` is `afd16.NL.clubs`, so files can be named after their folder path (Data#106). Includes and a custom root follow one rule: the name ends in `.level1.json` (any letter case), and what comes before it has no leading, trailing or doubled dot. Two things differ from before: text after `.json` (`clubsNL.level1.json.bak`) is now rejected, and a custom root URL that is not a Level 1 file name gets the `fileName` `customLevel1Root` instead of the part before its first dot. Released apps skip an include with a dotted name, so the data keeps undotted names until Data#108 (iOS 3.0.7).

* __A Level 1 header may carry `minimumDataPackageVersion`.__
When it is higher than `PhotoClubHubDataVersion.semver` (compared number by number), the file still loads. Every such request is logged. The highest version asked for in the pass, with the name of a file that asked for it, is kept in `LevelLoader.newerPackageRequest`, and each app decides what to tell its users (Photo-Club-Hub#899, Photo-Club-Hub-HTML#282). A value that is not a dotted number stops a Debug build and is ignored by a Release build. Released apps ignore the field, so only apps built with Data 3.9.0 or later act on it (Data#107).

MODEL

* __New Core Data model version `Photo_Club_Hub_3_9_0`: one `obsolete` flag on every entity that pruning will need.__
`Expertise`, `PhotographerExpertise`, `Photographer`, `LocalizedRemark` and `LocalizedExpertise` get a non-optional Boolean `obsolete` (default false), although nothing reads or writes it yet. It reserves the design for pruning (Data#39): a two-phase sweep marks records before a load, clears the mark on every record a JSON file lists, and afterwards deletes what is still marked. The rule for which entities get it: every entity whose records a JSON file states directly. A photographer, their expertises and an expertise can each be stated by several files (each of a photographer's clubs, or Level 0 and Level 2), so one file's silence can't decide them; a club's remark per language can come from its Level 1 entry and its own Level 2 file; an expertise's translations come from Level 0 alone, and use the same flag for consistency rather than a simpler local rule. Not flagged: `Language` (never deleted, since that would cascade to remarks and translations; a withdrawn language is `isSupported: false`), `LogEntry` (already deletes rows past the end of the file's logbook), `LocalizedAddress` (a geocoder cache, not stated by any file) and `OrganizationType` (a fixed set). `Organization.localizedAddresses_` and `Language.localizedAddresses_` now have delete rule Cascade instead of Nullify, so a pruned organization takes its cached addresses with it rather than leaving orphan rows; an address row belongs to one organization in one language, so it can't outlive either. Languages are never deleted, so the second rule only matters if that changes, but it now matches Language's other two children (remarks and translations). The two existing flags for the same purpose get the same name: `Organization.removeOrganization` and `MemberPortfolio.removeMember` are now both `obsolete`, so every entity uses one name. The renames carry renaming identifiers (`removeOrganization`, and `obsolete`, which `removeMember` already had from its own earlier name), so a lightweight migration keeps the stored values; no data reset is needed. `3_8_0` has shipped with v3.8.0 and stays untouched. `CoreDataMigrationTest` now also migrates a store written with `3_8_0`, and checks that both renamed flags keep their value, that a migrated `Expertise` and `Photographer` get `obsolete` = false, and that deleting a migrated organization removes its cached address. A new test in `GeocodingCountsTest` checks both address delete rules, and that another organization in the same town keeps its own rows.

---------------------------------------------------------------------------

### 3.8.0 (GitHub commit 08c90f9) 06-11-2026

DATA

* `fcVeghel.level2.json`
One `membershipStartDate` was written `2022-02-8`; it is now `2022-02-08` because the parsing is now stricter.

* `TemplateMax.level1.json`
Shows `badWebsites` and a `logbook` on both clubs, and on a new fictional museum that has closed. The example data names nothing real. Mirrored identically in the iOS repo's live copy. The template club itself appears in both apps, but through `TemplateMax.level2.json`: this Level 1 file isn't loaded yet (Data#8), so these keys have no effect in the apps yet.

BEHAVIOR

* __Stopped clubs and museums stay in their Level 1 file, flagged, instead of being deleted.__
A Level 1 record can now hold a `logbook`: an array of entries with `date`, `author` (a role or, if appropriate, a person's name) and `text`, plus an optional `isFormerClub` or `isFormerMuseum`. The last entry with either key decides whether the organization is former; if no entry has one, it isn't. The two keys are aliases accepted on any record, and if one entry has both with different values, the record's own key wins. Array order is the only order: no logic reads `date`. The entries are stored as `LogEntry` rows, updated in place on every load, and the result as `Organization.isFormerOrganization`. Removing the logbook from the file removes the rows and clears the flag. Only a Level 1 file decides this: a club's own Level 2 file can't (Data#91, Data#92).

* __`Organization.count(context:organizationTypeE:)` now leaves out former organizations.__
It combines its type filter with `Organization.currentPredicate`, so the iOS README's count of photo clubs includes only active ones (vdhamer/Photo-Club-Hub#891). Its only caller is that README text, in the iOS app. No production JSON flags an organization as former yet, so the number won't change until one does.

* __A website listed as bad is never stored.__
A Level 1 record can now hold `badWebsites`, an array of URLs stored as written. A club's `website` that matches one is not stored, and a stored one is cleared, whichever file supplies it, Level 2 included. Matching uses `URL.canonicalString` (see STRUCTURAL) (Data#91).

* __More bad data stops a Debug build.__
A Release build keeps what it can, as before. New cases:
  * A log entry without a `date`, `author` or `text`, or with a blank one. Each field gets its own message.
  * A log entry dated more than one day before the entry above it. One day is allowed, for dates written in two time zones.
  * An `isFormerClub` or `isFormerMuseum` that isn't `true` or `false`, such as a quoted `"true"`.
  * A `badWebsites` that isn't an array, or holds something that isn't a string or can't be compared as a URL.
  * A `logbook` or `badWebsites` in a Level 2 file's `club` block, which only Level 1 can supply until Data#92.

* __Every JSON date must be a real calendar day written as `YYYY-MM-DD`.__
This applies to `birthday`, `membershipStartDate`, `membershipEndDate` and a log entry's `date`, all read by `String.extractDate()`. Before, it also accepted forms like `2026-2-3` and `26-10-29`, and `?` as "unknown". Those now stop a Debug build like any malformed date, and a Release build leaves the date unset, as it already did for malformed dates. A missing key still means "no date". The one live date in a loose form is fixed (see DATA).

MODEL

* __Data model update__
Adds the entity `LogEntry` (`date_`, `author_`, `text_`, an optional `isFormerOrganization_`, `position` and `originalDataSourceLevel`, unique per organization, level and position), and to `Organization` the attributes `isFormerOrganization` (default false) and `badWebsites_`, and the relationship `logEntries_` (deleting an organization deletes its log). `originalDataSourceLevel` is always 1 until Data#92 lets a Level 2 file hold a logbook; it is in the model now so that Data#92 needs no migration. All of this is additive, for a lightweight migration. The new `CoreDataMigrationTest` migrates stores written with `3_7_0` (iOS 3.0.3 and 3.0.4) and `3_5_0` (iOS 3.0.2), and a copy of a real simulator store migrated in place with every row kept. To let that test use the shared model, `PersistenceController.model` is now internal instead of private.

API

* __New `Organization.currentPredicate` and `MemberPortfolio.currentOrganizationPredicate`.__
"Current" means not former. An app combines them with its own filters, so that the Maps and Clubs tabs leave out former clubs and museums (vdhamer/Photo-Club-Hub#891). They are computed properties, because `NSPredicate` isn't `Sendable`.

* __New public `Organization.logEntries`, `Organization.badWebsites` and `Organization.isFormerOrganization`, and the `LogEntry` wrappers `date`, `author`, `text` and `isFormerOrganization`.__
`logEntries` is sorted by level, then by position in the file. A missing or blank `author` or `text` reads as `Author?` or `Text?`, and a missing date as `Date.distantPast`, so a broken entry is visible to someone reading the log. Additive, so a MINOR change.

* __New `Organization.fullNameLocalizedTown(for:)`.__
The name as users should see it: `fullName` followed by the town in the required language, such as "Museum Ludwig (Keulen)" in Dutch. The town is left out when the name already contains the stored town or the localized one, so "Fotomuseum Den Haag" has no suffix in any language. Without a translation, or when Apple's geocoder returned no town, the stored `town` is shown. `fullNameTown` is unchanged, because the iOS Clubs tab uses it as a section id (Data#88). Additive, so a MINOR change.

STRUCTURAL

* __Tests that install the `ifDebugFatalError` spy now run one at a time.__
The spy is process-global, so two such tests running in parallel could remove each other's spy and abort the whole suite: with the new logbook tests, a parallel `swift test` aborted every time. The new test trait `.usesIfDebugFatalErrorSpy` runs those tests one at a time, while all others stay parallel. One gap remains, so Data#1 stays open and CI keeps `--no-parallel`.

* The package now depends on [WebURL](https://github.com/karwa/swift-url), pinned `.upToNextMinor(from: "0.4.2")` (resolved to 0.4.2, plus its dependency `swift-system` 1.8.1). `URL.canonicalString` uses it to decide whether two URLs name the same website, so a club's website is matched against the list of bad websites whatever its capitalization, scheme, `www.` prefix, default port, fragment or trailing slash (Data#93, Data#91). Both apps pick up the two new packages when they next resolve this package. WebURL is a 0.x package that has not changed since 2024; the risk of that was accepted in Data#93.

---------------------------------------------------------------------------

### 3.7.2 (GitHub commit 1040ba0) 25-10-2026

DATA

All changes below are mirrored identically in the iOS repo's live copy, which is what the apps load; the files here are the bundled fallback.

* `clubsNL16.level1.json` and `root.level1.json`
Collectief de Verbeelding moved from Waalre to Eindhoven, town and pin. `town` is part of `OrganizationID`, so this is a rename to the loader: the one-time reset that iOS 3.0.4 runs with the key from 3.7.1 clears the old entry (vdhamer/Photo-Club-Hub#883), because the change reached the live copy before that build. In `clubsNL16` the club moved into the Eindhoven run, so the file stays sorted by town. Only app versions before 2.9.0 read `root.level1.json`; they get no reset and show the club twice.

---------------------------------------------------------------------------

### 3.7.1 (GitHub commit a0ccbd0) 24-10-2026

DATA

All changes below are mirrored identically in the iOS repo's live copy, which is what the apps load; the files here are the bundled fallback.

* `clubsNL06.level1.json`
33 clubs added to the 3 nature clubs already listed: 13 Fotobond clubs and 18 independent ones from the second search pass of Data#68, reviewed in Data#77, plus two independent ones found on fotoexpositie.nl: the Oostgelders Fotografen en Kunstenaars Collectief (Aalten) and Fotocollectief Natuurmoment (Buren). The remarks of the 3 nature clubs were rewritten as well. Additions only, so no data reset is needed.

* `clubsNL03.level1.json`
7 independent clubs added from the first search pass of Data#68, reviewed with the afdeling's contact. Four existing clubs had their name or town corrected, which needs the data reset of vdhamer/Photo-Club-Hub#883. Afovera's pin moved to the centre of Assen, and every club has a remark.

* `clubsNL04.level1.json`
Fotoclub Positief (Hasselt) added, an independent club.

* `clubsNL05.level1.json`
Fotoclub Berkelland (Haarlo) added, Fotobond club 0588.

* `clubsNL16.level1.json`
Collectief de Verbeelding (Waalre) now links to its new site, collectief-de-verbeelding.nl: its old domain serves a casino site. Fotocollectief 2020 (Vught) moved by 0.0001° (about 10 m), because it shared its exact coordinates with another club. Fotocollectief ISO 2016 (Den Bosch) is no longer listed, which needs the data reset of vdhamer/Photo-Club-Hub#883. The clubs are now sorted by town.

* `root.level1.json`
"New York" is now "New York City", and Collectief de Verbeelding's website is corrected here too. Only app versions before 2.9.0 read this file.

* `clubsNL03`, `clubsNL16`, `TemplateMax`, `Persoonlijk03` and `fcVeghel`
The translations of each text are now listed in order of language code (DE, EN, FR, NL). The loader ignores the order; it only makes the files easier to read.

* `fgWaalre.level2.json` and `fcEricamera.level2.json`
All 38 portfolio links (`level3URL`) to vdhamer.com now use https, which that server offers since 23 Oct 2026 (vdhamer/Photo-Club-Hub-Project#5). This lets the apps drop their exception for plain http (vdhamer/Photo-Club-Hub#145).

BEHAVIOR

* __One-time database reset.__
A club is identified by `fullName` plus `town`, so the four `clubsNL03` corrections are not renames to the loader: each creates a second record beside the stale one, because obsolete Level 1 records are not pruned yet (Data#39). The clubs are Fotoclub Westerveld e.o. (town Westerveld → Wapserveen, and formerly "Fotoclub Westerveld en Omstreken"), FotoClub De Wolden, Vereniging van Natuurfotografen Drenthe and Fotogroep Meppel. The removal of Fotocollectief ISO 2016 (Den Bosch) from `clubsNL16` leaves a stale record for the same reason. The reset key therefore becomes `dataResetPending304b4669`, which wipes the database once at first launch of app 3.0.4 (4669) and reloads it clean; `dataResetPending302b4667` moves to `prevUserDefaultsKeys`. A consuming app must carry the same string in its `Settings.bundle/Root.plist` (vdhamer/Photo-Club-Hub#883).

* __A changed nickname reaches existing installs.__
`nickName` is now updated like the other non-identifying fields of a club: a new value in Level 1 replaces the stored one, and a missing one leaves it alone. For a club with a hardcoded `MembersProvider`, Level 2 writes the provider's nickname after Level 1, so there a change must be made in the Level 1 entry, the provider, and the Level 2 file's name and `club` block together, until Data#8 retires the providers. Before, it was only ever set once, so a nickname change needed a data reset like a rename (Data#75, Question 1). Two tests in `OrganizationFindCreateUpdateTest` cover both cases.

* __vdhamer.com URLs built in code use https.__
`MemberPortfolio.emptyPortfolioURL`, the page shown for a member without a portfolio of their own, and the default `level2URL` of a club now start with `https://`, so they keep working once an app no longer allows plain http to vdhamer.com (Data#86). The test that expects the placeholder's `config.xml` URL changed with it.

STRUCTURAL

* `TemplateMax.level1.json` is now a bundled resource (`Package.swift`), like the other Level 1 files.
* `FileOrganization+FindCreateUpdate.swift` is renamed to `Organization+FindCreateUpdate.swift` for consistency reasons.

DOCUMENTATION

* `CLAUDE.md` names the fourth repo, Photo-Club-Hub-Project, for project-wide work (vdhamer/Photo-Club-Hub-Project#1).

---------------------------------------------------------------------------

### 3.7.0 (GitHub commit 7f11398) 10-10-2026

DATA

* `fegGemert.level2.json`
The club's only listed member has left the club. He is marked as a former member (`isFormerMember`, with a `membershipEndDate` but no known start date) rather than removed: the file stays valid, so its loader stays as it is, and the next load updates the existing record without a data reset. Mirrored identically in the iOS repo's live copy.

* `root.level0.json`
12 typos fixed in the expertise descriptions ("usage", Dutch and English), also in the `rootTest.level0.json` test fixture. Expertise names and ids are unchanged. Abstract's `dateAdded` moved into `optional`, like all the others (not read by any code). Mirrored identically in the iOS repo's live copy.

* `clubsNL17.level1.json`
Fotoclub Océ (Venlo) added, the first club in Fotobond afdeling 17, at Level 1.

* `clubsNL03`, `clubsNL04`, `clubsNL16`, `clubTemplates` and `museums*.level1.json`
About 80 typos and spelling errors fixed in the remarks about clubs and museums (Dutch, English and one German), and the English remarks now use US spelling. A Level 2 remark overrules the Level 1 one, so the same fixes went into four Level 2 files (`Persoonlijk03`, `fcVeghel`, `ffcShot71`, `fgOirschot`), and the `Persoonlijk16` Level 1 remark now copies its Level 2 wording. The `TemplateMax` remarks, which explain this override, were corrected in the bundled files and the matching test fixtures, and no longer mention the legacy `root.level1.json`. Only remark text changed, so no club's identity did. Mirrored identically in the iOS repo's live copy.

BEHAVIOR

* __The "no remark" placeholder is now translated.__
A club or museum without a usable remark showed "No remark currently available for club …" in English, also to Dutch users, because the lookup omitted `bundle:` and so searched the app's strings instead of this package's `PhotoClubHubData` table. Previews with *Show non-localized strings* displayed it in capitals. The word "club" or "museum" came from the raw type name and was never translated either, so there are now three strings (club, museum, unknown type), each with a Dutch translation. The three `localizedPlural` strings had the same missing `bundle:` and got it too.

* __A deceased member is always a former member.__
The Level 2 reader marked a member with `"isDeceased": true` as former, but read `isFormerMember` afterwards, so an explicit `"isFormerMember": false` in the same `status` undid it. The rule is now applied after both keys are read. No live file has that combination. Found while working on vdhamer/Photo-Club-Hub#609; covered by the new `MemberRolesAndStatusTest`.

STRUCTURAL

* __New public `OrganizationType.organizationTypeEnum`.__
Returns the type as an `OrganizationTypeEnum`, so an app can describe an organization's type without Core Data, e.g. in a SwiftUI preview. Falls back to `.unknown` for a stored name outside the enum, which only a damaged store can hold: every `OrganizationType` is created from an enum value. Moved here from the iOS app (vdhamer/Photo-Club-Hub#867), next to `isClub`, `isMuseum` and `isUnknown`. Additive, so a MINOR change.

* __New Core Data model version `Photo_Club_Hub_3_7_0`.__
Byte-identical to `3_6_0`, as this release has no schema change, and is now  the current version. `3_6_0` has shipped and stays untouched.

---------------------------------------------------------------------------

### 3.6.0 (GitHub commit 02acebe) 24-09-2026

BEHAVIOR

* __Every `PersistenceController` shares one copy of the data model.__
Each instance used to load its own `NSManagedObjectModel`. Core Data maps an entity class such as `Organization` to the model that describes it, so two loaded copies made `Organization.entity()` ambiguous, and a SwiftUI `@FetchRequest` built from it threw "A fetch request must have an entity". The apps create only `shared`, so users never hit it. Xcode previews did: many previews run in one process, where `shared`, `preview` and the previews' own in-memory stores meet, and in the iOS app five previews failed or rendered depending on which previews had run before them. The model is now loaded once per process, in a `static` property.

MODEL

* __`Organization.isMapScrollLocked` is removed, from the model (`Photo_Club_Hub_3_6_0`) and from the public API.__
It held whether an organization's map on the iOS Maps screen was locked, and was persisted across launches. The iOS app now keeps that lock as view state that starts locked. Therefore a map is always either locked on its club or unlocked on a view the user chose (vdhamer/Photo-Club-Hub#866). No app uses the attribute any more, and the HTML app has so far never displayed maps at all. The store's lightweight migration drops the column.
Removing a public symbol would, formally, call for a major version under semantic versioning. This modification is deliberately done in a minor version instead: the only known consumers are the two Photo Club Hub apps, and neither uses it. An app commit that still uses `isMapScrollLocked` fails to compile once it resolves 3.6.0; for the iOS app that is `main` until vdhamer/Photo-Club-Hub#804 is merged.

---------------------------------------------------------------------------

### 3.5.0 (GitHub commit ca6e962) 20-09-2026

BEHAVIOR

* __`PersistenceController` seeds the organization types as soon as the store opens.__
Level 1 loads each include file in its own background context, and every club points at the same `club` row of `OrganizationType`. When that row did not exist yet, two contexts could both insert it, and Core Data threw on the relationship. Both apps were protected because they call `OrganizationType.initConstants` before loading, but `loadAllLevels` itself was not: `LevelLoaderTest`, which starts from an empty in-memory store, aborted once eleven club files loaded in parallel. `PersistenceController.init` now seeds the three rows on a private context before any view or loader runs, and on an existing store that only fetches. The apps' own calls become redundant once they resolve this version, and can be dropped then (Data#60).

* __A Level 1 file without a bundled copy still loads from its online copy.__
The loader looked for a bundled copy of each file before trying the online one, and gave up on the file when there was no bundled copy: skipped in Release builds, a trap in Debug builds. Because the Level 1 tree is read from live data, it can "Include" files newer than the app reading it, and on 19 Sept 2026 fourteen new `clubsNLxx` files did exactly that. All released versions of the app skipped them, and the Debug build of the iOS app crashed on launch (with a console message). A missing bundled copy is now reported as an error only when the bundle is the sole source (`useOnlyInBundleFile`, as in the tests), where it really is a build mistake. Otherwise it is logged, and the online copy is used. Released apps keep the old behavior until their users update to the newer version (Data#62).

DATA

* `clubsNL01`, `clubsNL02`, `clubsNL04` to `clubsNL12`, `clubsNL14`, `clubsNL15`, `clubsNL17` (new), `clubsNL03`, `clubsNL16`, `clubsNL.level1.json`
Fourteen nature photography clubs, none of them Fotobond members, placed in one Level 1 file per Fotobond afdeling, each included from `clubsNL.level1.json`. Five more files (`clubsNL01`, `clubsNL09`, `clubsNL14`, `clubsNL15`, `clubsNL17`) are empty placeholders, so every afdeling now has a file to add clubs to. The fourteen new files are bundled through `Package.swift`. Mirrored identically in the iOS repo's live copy (Data#59).

* `clubsNL16`, `root.level1.json`, `fcVeghel.level2.json`
One Club in Veghel is "Fotogroep Zooomm" (nickname `fgZooomm`), as it spells itself, not "Zoomm". Renamed everywhere, including other clubs' remarks. Because a club is identified by name and town, a device that loaded the old spelling keeps it until the iOS app's 3.0.2 data reset. Mirrored identically in the iOS repo's live copy.

---------------------------------------------------------------------------

### 3.4.0 (GitHub commit 3daae31) 17-09-2026

STRUCTURAL

* __Tests read only their own frozen JSON fixtures.__
Four Level 2 fixtures (`TemplateMin`, `TemplateMax`, `fgDeGender`, `fgWaalre`) had never actually been read. `FetchAndProcessFile.urlForBundledResource` searches the package's own bundle before the test bundle, so a fixture sharing a production file's name was shadowed by it, and the tests asserted against live data while appearing to use their fixtures. It surfaced when adding three expertises to one fgDeGender member turned CI red on correct work. The fixtures now carry a `Test` suffix with a matching `nickName` inside, and the tests load them through `Level2JsonReader.load` rather than the `*MembersProvider` types, which request a club's real nickname; the expected counts follow the frozen data. `LanguageUpgradeInPlaceTest` and `LoadOrderIndependenceTest` moved from the production `root.level0.json` to `rootTest.level0.json`, which leaves `LevelLoaderTest`, whose subject is the production file set itself, as the one test reading production files. The policy and that exception are written down in README.md ("Tests run against frozen data") and in CLAUDE.md. Tests and documentation only: nothing a consumer can observe changed.

* __Weekly check that the fixtures keep up with production JSON.__
Frozen fixtures mean nothing in the suite notices when production gains a JSON field they lack. A new `weekly-sweep.yml` job runs `scripts/check-fixture-coverage.py`, which compares structure rather than content: every key path used by a production file (the iOS repo's live `JSON/` merged with this package's copy) must occur in some fixture of the same level. A new member adds no key path, so everyday data edits pass; a new or misplaced field fails the sweep, which is the cue to update a fixture, re-check the counts the tests assert, and consider a test for the new field. New values, such as a new expertise id, go unnoticed (Data#55).

* __Weekly check that JuiceBox galleries are well-formed XML.__
The apps find a member's featured image with a regular expression over the club's JuiceBox `config.xml`, and it needs only `imageURL` followed by `thumbURL`. Whether the document parses at all is invisible to it, so a member's row can show the right thumbnail and link while the gallery renders as a blank page, with nothing logged because the regex succeeded. A Lightroom Classic release between 2026-05-26 and 2026-09-12 made that reachable in the field: it writes an empty metadata value as `<div></div>`, and a raw `<` inside the `linkURL` attribute makes the whole document ill-formed. A new `weekly-sweep.yml` job runs `scripts/check-juicebox-galleries.py`, which fetches every distinct `level3URL` in the Level 2 files and parses those whose body carries a `<juiceboxgallery>` root element — asking the server rather than hardcoding which clubs use JuiceBox, and skipping hosts that answer any path with their own HTML. The first run checked 30 galleries and found none malformed; it takes two to three minutes, nearly all of it waiting on other people's servers. The regex itself is unchanged: this reports the damage rather than repairing it (Data#54).

* __One rule for "does this address still need geocoding", and counts built on it.__
The rule existed twice — inside `OrganizationGeocoder.buildWorkItems` for the site generator, and in the iOS Maps screen's own geocoder — with no shared retry or cooldown policy and two spellings of the placeholder written when Apple answers without a name. It now lives once, as `Organization.needsLocalizedAddress(for:)`: true when the organization has no `LocalizedAddress` row for that language, or when the row was derived from coordinates it no longer has. `LocalizedAddress.geocodingCounts(context:)` counts by that same rule and returns `GeocodingCounts` (`total`, `completed`, `waiting`, `onErrorPlaceholders`), counted per (organization × supported language) combination because one combination is one request to Apple — the unit a progress indicator needs. A stored `"Town?"` or `"Country?"` counts as `onErrorPlaceholders` rather than `waiting`: Apple has answered for those coordinates and is not asked again, so waiting does not help. Nothing observable changes in this release: the geocoder now asks the shared rule instead of its own copy, and the counts have no caller yet. Photo-Club-Hub-HTML#271 is the first, warning at *Generate* when placeholders were published and counting down in the footer while translation continues; Data#38 then moves the iOS Maps screen onto the same geocoder (Data#57).

* __Supported languages are declared in Level 0, not inferred from the data.__
Which languages the geocoder translates into, and the website generates pages for, was "every `Language` with at least one expertise translation". That inferred the set from data whose variation is legitimate: one expertise translated into an extra language would have made that language supported, so the geocoder would have started translating into it. Level 0's `languages` entries now carry `"isSupported": true` for English and Dutch, `Language` gains a matching `isSupported` attribute in the new `Photo_Club_Hub_3_4_0` model version (non-optional Boolean defaulting to false, so lightweight migration fills existing rows), and `Language.supportedLanguages(context:)` returns exactly the flagged rows, sorted by ISO code. German stays declared in Level 0 without the key, and so unsupported. The attribute is `public internal(set)`: consumers read it, only the package writes it, and only `Level0JsonReader` passes the value, so rows created for remarks, expertise translations or by `initConstants` never change it. An absent key leaves the stored flag alone, matching the role booleans in a Level 2 file, which `MemberRolesAndStatus` guards with `.exists()`: only an explicit `true` or `false` changes a stored value. So dropping a language's entry and dropping only its `isSupported` line behave identically, and withdrawing support needs `"isSupported": false` or a database reset until the wider obsolete-value handling of Data#39 arrives. The key must reach the live `JSON/root.level0.json` before this version is tagged, since every row starts unflagged and a Level 0 file that flags nothing therefore leaves no language supported at all; older apps ignore the unknown key, their readers requiring only `isoCode` and `languageNameEN` (Data#57).

DATA

* `fcDenDungen.level2.json`
Removed a stray `birthday` placed directly under a member. The same value is also inside that member's `optional`, which is the only place the reader looks, so nothing a user sees changes. Removed identically from the iOS repo's live copy. Found by the new fixture check on its first run (Data#55).

---------------------------------------------------------------------------

### 3.3.0 (GitHub commit 16cdeef) 09-09-2026

BEHAVIOR

* __The default thumbnail no longer points at a private HTTP server.__`
MemberPortfolio.featuredImageThumbnail` returned a hardcoded `http://www.vdhamer.com/...` URL for every photographer without a featured image. That host currently serves no HTTPS at all, so on the generated website, which is published over HTTPS, browsers dropped the image: 90 occurrences across 30 of its 103 pages, and on 18 of those it was the only broken image. Both apps hid this behind an ATS exception for that domain, so it was visible only in a browser (Data#52, Photo-Club-Hub-HTML#264). The image now ships in this repo as `images/placeholderThumbnail.jpg` and is fetched over https from `raw.githubusercontent.com`; it was re-cut square at 512 x 512 — the largest surface showing it is the iOS 160 pt cell at 3x — since the members table renders it in a 1:1 cell and the old 150 x 112 JuiceBox thumbnail was cropped and upscaled to fill it. The picture is deliberately loud — a red circle captioned "No images available here yet" — because its job is to make a photographer or club contact supply a real one, so a quieter replacement would look like an improvement while failing the only test that matters. Its sibling `MemberPortfolio.emptyPortfolioURL`, the portfolio link shown for those same members, still points at the same HTTP host: a navigation rather than a subresource, so no browser blocks it and it was left alone here.

API

* __`Organization.localizedTown` and `Organization.localizedCountry` are gone.__
Each was a single untagged string per organization: one slot, so "the Dutch name" and "the English name" could not both exist, and nothing recorded which was stored. `LocalizedAddress` has modelled this properly for some time — one row per (organization × language) — and both apps moved onto it in Photo-Club-Hub#827. What made removal worth doing rather than merely tidy is that they had become misleading: since nothing writes the underlying column any more, the getter returned its Core Data default, `"Town?"`, for every organization, permanently, while sitting beside the correct `localizedTown(for:)` and being shorter to type. That is the trap shape that cost Photo-Club-Hub#825. Removing public API is strictly MAJOR, but neither app referenced these, so it is treated as MINOR on the same reasoning as Data#19, Data#26 and Data#28 (Data#40).

STRUCTURAL

* __`PersonName` now normalizes the two parts that identify a photographer.__
A `Photographer` is looked up on `(givenName_, infixName_, familyName_)`, so a difference in spelling does not correct a person: it creates a second one, keeping the first alongside it with its memberships and portfolio, and nothing prunes it. `infixName` is therefore lowercased, and a compound family name is written one way whichever way it arrives, with a single hyphen carrying no spaces and the second name keeping the space before its own infix. So `Haaren - van de Kaa`, `Haaren-van-de-Kaa` and `Haaren-Van de Kaa` all arrive as `Haaren-van de Kaa`. Applied in the initializer, which is the only way a `PersonName` is built, so every path gets it including the Level 2 loader; `fullNameWithParenthesizedRole` is synthesized from the normalized parts, while a caller-supplied display name is left alone. **This changes stored values**: consumers correcting existing spellings need a data reset, which is what Photo-Club-Hub build 4667 does. Note the boundary, since it is easy to lose: this tidies parts that have already been separated, while deciding *where* the infix sits in a name read as one string is detection and belongs to whatever produced the parts (Data#50, Photo-Club-Hub#841).

* __New Core Data model version `Photo_Club_Hub_3_3_0`__
With `localizedTownDepr_` and `localizedCountryDepr_` removed from `Organization`. Dropping attributes is compatible with lightweight migration, so no mapping model is needed; a store in the field migrates on first launch after a consumer's version pin moves, and no data is lost because nothing has read those columns since 3.1.0. `Photo_Club_Hub_3_2_0` is untouched, being shipped. The matching entries in `Organization+CoreDataProperties.swift` were removed by hand, as the model's Manual/None codegen requires. `LocalizedAddress.localizedTown_` and `localizedCountry_` are unaffected — they differ from the removed names only by the `Depr_` suffix, and they are the working mechanism.

---------------------------------------------------------------------------

### 3.2.0 (GitHub commit 854c1ef) 01-09-2026

STRUCTURAL

* __New Core Data model version `Photo_Club_Hub_3_2_0`.__ 
Byte-identical to `3_1_0`: this release changes no schema, and a version is created per release regardless so that the model name never lags the version shipping it. A shipped version must stay immutable, because stores in the field are matched by hash, so 3_1_0 is left untouched and a fresh container is opened for the next schema change to edit.

API

* __`LocalizedAddressStrings` is now `LocalizedAddressFields`.__
The plural read as "one string per language", which is the one axis this type does not vary on: it carries the town and the country of *one* address in *one* language, and the per-language dimension is the `LocalizedAddress` rows themselves. "Fields" also survives a third field — a region or a postcode would leave `LocalizedTownCountry` needing another rename. The parameter label follows, `newLocalizedAddressStrings:` becoming `newLocalizedAddressFields:`, keeping its pairing with `newCoordinates:`. Renaming public API is strictly MAJOR, but this type was published two hours earlier in 3.1.0 with no consumer outside this package, so it is treated as MINOR on the same reasoning as Data#19, Data#26 and Data#28. Note that neither MINOR nor PATCH would have protected a consumer here — both are adopted automatically under the `.upToNextMajor(from: "3.0.0")` pin the README recommends — so the number is a statement about what changed rather than a shield (Photo-Club-Hub#827).

---------------------------------------------------------------------------

### 3.1.0 (GitHub commit 2f34b04) 01-09-2026

API

* __`loadAllLevels` accepts a `level1RootURL`.__
An optional URL that replaces the built-in `root_` Level 1 file with one the user named, so a tree about cats or trains can reuse the app without this project's involvement (Photo-Club-Hub#829). Passing it changes two further things. The hardcoded Level 2 club list is skipped, because those fifteen clubs are the production tree's own content and `findCreateUpdate` would inject them into a dataset that never listed them. And no bundled copy may stand in, so a mistyped URL fails visibly instead of quietly serving this project's clubs. Level 0 is loaded in full regardless: its expertises and languages come from this project's own file, cost nothing when a tree external to this project never references them, and the languages are needed either way — a tree wanting its own vocabulary is better served by a Level 0 override, once a use case exists, than by this package guessing whose data a URL holds. `nil` leaves every behavior unchanged.

* __`Organization.localizedTown(for:)` and `Organization.localizedCountry(for:)`.__
Two accessors that answer "what is this organization's town or country in this language", reading the `LocalizedAddress` row for that language and supplying the fallback when no row exists yet. The town falls back to the unlocalized `town` the JSON supplied, which is a real name that simply is untranslated; the country has no unlocalized counterpart on Organization (because it is not supplied in `*.level1.json` or `*.level2.json` files), so it falls back to `LocalizedAddress.unknownCountry` constant. Both consumers had been unwrapping `localizedTown_` / `localizedCountry_` at the call site with fallbacks of their own — `?? ""` and `?? club.town` in the site generator, the deprecated single-slot columns on iOS — which is how the two ended up disagreeing about what an un-geocoded club looks like. Written for Photo-Club-Hub#827, where the iOS Maps screen moves onto language-keyed rows, and it is what Data#38 converges the rest of that screen onto.

* __`LocalizedAddress.localizedTown` and `.localizedCountry` are now public.__
The non-optional wrappers already existed but were package-internal, so the one consumer that needed them reached past them to the underscored attributes instead. Widening them restores the rule that an optional `property_` is read through its non-optional `property`, and it is what makes the two `Organization` accessors above able to return a plain `String`.
Backwwards compatible because this just adds a public (Data#38).

* __`MemberPortfolio.latestImageSeen` is gone.__
An optional `Boolean` (default `NO`) that nothing in any of the three repositories ever read or wrote — only the generated accessor mentioned it. The name and type make the intent legible: a per-member read-marker for a "new images since you last looked" feature, presumably paired with subscribing to a photographer or to a club's members. That feature was never built and has not been on the radar for years, and it had been carried in 33 of the model's 34 versions. Removed from `Photo_Club_Hub_3_1_0` and from `MemberPortfolio+CoreDataProperties.swift`. Dropping an optional attribute is a lightweight-migration change needing no mapping model, and no data is lost because no non-default value was ever written. The generated accessor was `public`, so this is strictly a source-breaking API removal, but it provably had no users outside the package — the same reasoning as Data#19, Data#26 and Data#28 (Data#29).

* __`DeletionScope.expertisesOnly` is gone
.__`Model.DeletionScope` is public, so all three of its cases were, but `.expertisesOnly` had seven call sites and every one was in this package's own tests: it deletes `Expertise`, `LocalizedExpertise` and `PhotographerExpertise` and returns early, which is a fixture reset rather than anything a client wants. Swift has no per-case access control, so the case could not be narrowed the way Data#26 narrowed the load entry points; instead `DeletionScope` keeps `.standard` and `.all`, and an `internal` `Model.deleteExpertises(viewContext:)` serves the tests. The three deletions moved into a shared private helper, so `deleteCoreDataObjects` and the new entry point cannot drift apart. As with Data#19 and Data#26, removing public API is strictly a MAJOR change, but this case provably had no users outside the package: the apps pass `.all` (Photo-Club-Hub, twice) and `.standard` (Photo-Club-Hub-HTML, once), and neither needs a change (Data#28).

STRUCTURAL

* __Level 1 Includes are fetched at the URL they are written with
.__`extractIncludeNames` kept only the base filename of each `level1URLIncludes` entry and recomposed it against the hardcoded `dataSourcePath`, so an include hosted anywhere else was fetched from this repo and 404'd — a root override alone could never have worked. It now returns `Level1Source` values carrying both halves: the URL is fetched, while the name still resolves the embedded copy and keys the visited-file guard and the loop detection. `Level1Source` validates as it constructs — `init(urlString:) throws` a `Level1URLError` saying whether the string is not a URL, is not https, or does not name a `<name>.level1.json` file — so the three inline guards in `extractIncludes` become one `try`, and the app half gets the same rule to validate its Settings field against rather than writing a second one. This changes the bytes on the wire for this project's own includes too, since `root_.level1.json` writes them as `.../Photo-Club-Hub/refs/heads/main/JSON/...` while `dataSourcePath` uses `.../Photo-Club-Hub/main/JSON/`. Both are valid raw.githubusercontent spellings of identical content (Photo-Club-Hub#829).

* __One spelling of "no localized name".__
 Five different values stood for it. The Core Data defaults for `LocalizedAddress.localizedTown_` / `localizedCountry_` ("Town?" / "Country?"), the same defaults on the deprecated `Organization.localizedTownDepr_` / `localizedCountryDepr_`, `"ErrorTown"` / `"ErrorCountry"` in the `Organization` getters, `""` in the `LocalizedAddress` getters, and `"⏳"` in `OrganizationGeocoder`. Of those, the two code fallbacks in the package were unreachable: both sets of attributes were non-optional and carried a `defaultValueString`, so the `??` could never fire, and it was the *model* default that surfaced on an un-geocoded iOS card. The `LocalizedAddress` pair is now genuinely optional in `Photo_Club_Hub_3_1_0` with the `defaultValueString` removed, and the placeholder text lives once, in `LocalizedAddress.unknownTown` / `.unknownCountry`. The `"ErrorTown"` / `"ErrorCountry"` pair will be removed as part of Data#40. `OrganizationGeocoder` wrote `"⏳"` when Apple returned a placemark carrying no city or region name, and now writes the same two constants: with a row present meaning "geocoding ran", a placeholder inside one can only mean Apple had no name, so the distinction the hourglass carried is already implied by the row existing. Published pages show "Town?" / "Country?" for those clubs instead of an emoji. Making an attribute optional and dropping its default is a lightweight-migration change needing no mapping model, and no generated property changed, because Core Data already declared both as `String?` (Photo-Club-Hub#827).

* __The Core Data model lives in one place again.__
 Two `Photo_Club_Hub.xcdatamodeld` bundles existed: this package's, and a copy inside the iOS app. Only this one was ever loaded — `PersistenceController` resolves the model from `Bundle.module`, and the app-side copy was in no build phase, so nothing was compiled from it. It had drifted to 37 versions against this package's 34, with `Photo_Club_Hub_3_1_0` current here against `Photo_Club_Hub_2_10_1`, which read as three releases of divergence at every glance. It was not: `3_0_1`, `3_0_2` and `3_1_0` started out byte-identical to `2_10_1` and to each other — empty version bumps added during app release preparation, a habit predating the model's move into this package. The three are now created here instead, the current version is `Photo_Club_Hub_3_1_0`, and the app-side bundle and its project references are gone. Keeping the content-free versions is deliberate: a shipped version has to stay immutable, because stores in the field are matched by hash and editing one in place breaks automatic migration, so every schema change gets a fresh container and duplicate content is the cheap price. The model version now tracks *this package's* release rather than the app's, which retires the last echo of the release train (Photo-Club-Hub#808). There is no `3_0_0`; none was created at the time, and that is left as history (Data#31).

* __New `PhotographerContentionTest`.__
 Level 2 files describe one club each, so the fourteen concurrent loaders normally touch disjoint rows. The exception is a photographer who belongs to two clubs: `Photographer` is constrained on `(familyName_, infixName_, givenName_)`, so both files describe the same row. Four tests pin where the field-by-field merge in `Photographer.update()` holds and where it stops. A birthday already in the store survives two clubs that do not mention one — the guarantee that matters, since a file omitting a birthday must never turn a known birthday back into "unknown". A club supplying a different birthday overwrites the stored one, there being no basis to prefer either. Colliding creates leave exactly one row under either save order. And when the row is created twice before either context saves, the merge policy decides the birthday rather than the field rules, so a nil can win: that costs an offered value rather than a stored one, and the next pass acquires it because by then the row exists. `MergePolicyTest` covers the same mechanism on `Expertise`, where awaiting Level 0 removes the collision; nothing pre-creates photographers (Data#22).

---------------------------------------------------------------------------

### 3.0.2 (GitHub commit 7f2e104) 26-08-2026

STRUCTURAL

* __Weekly cross-repo sweep.__
 New `.github/workflows/weekly-sweep.yml` runs on a schedule and compares `scripts/gate-and-stamp.sh` in Photo-Club-Hub against the copy in Photo-Club-Hub-HTML, failing when the two differ. They are meant to be byte-identical and nothing enforced that This package hosts the check because it is the only thing both apps depend on, so a check about *the pair* belongs in neither half, and a copy in each app repo would be two more files to keep in sync. Nothing is added to the package or to its build: the job reads only the two app repos, over public raw URLs, and needs no token. Later modules are appended as sibling jobs rather than as extra steps, so one failing check cannot mask another (Data#23).
* __UK to US spelling.__
 `colours` → `colors`, `optimisation` → `optimization`, `behaviour` → `behavior`, `normalised` → `normalized`, across 8 files including the tests. Comments only: no identifier was renamed, so nothing a consumer can observe changed. Consistency with the US-spelled frameworks the code sits on.

API

* __Narrowed the load entry points to `internal`.__
 `LevelLoader.loadAllLevels()` is meant to be the way in, but seventeen more `public` load entry points sat beside it: `Level0JsonReader.load()`, `Level1JsonReader.load()`, `Level2JsonReader.load()` and fourteen `*MembersProvider.load()`. Thirty-nine declarations across `ViewModel/ListReaders` and `IndividualClubs` drop to `internal` — not `package`, because all twenty test files use `@testable import` and this is a single-target package, so the wider level would buy nothing. As with Data#19, removing public API is strictly a MAJOR change, but these provably had no users outside the package. It is more than tidiness: a caller could start Level 2 with Level 0 never having run, which is exactly the `Expertise` uniqueness corruption `loadAllLevels()` exists to prevent, so the ordering rule stops being a convention and becomes a guarantee. One consumer had to change — the iOS MapsView preview called `Level1JsonReader`'s fire-and-forget initializer, which also loaded the legacy `root.level1.json` (Photo-Club-Hub#825). `LevelLoader` and `loadAllLevels()` remain public (Data#26).

---------------------------------------------------------------------------

### 3.0.1 (GitHub commit 6bc3474) 25-08-2026

API

* Removed `Settings.showTemplateClubs`. It read a `showTemplateClubs` key that no `Root.plist` ever offered and that nothing ever wrote, so it was permanently `false`, and it had no call site in this package or in either app. The in-app Maps toggle of the same name is `SettingsViewModel.showTemplateClubs` in Photo-Club-Hub, which is a different switch with its own storage and is unaffected. Removing public API is strictly a MAJOR change, but this one provably had no users (Data#19).

DATA

* Fotoclub Kiekus is in "Wanroij", not "Wanroy" — corrected in `clubsNL16.level1.json` and in the legacy `root.level1.json`. "Wanroij" is the official spelling (Photo-Club-Hub#810).
* __One-time database reset.__ `town` is part of `OrganizationID`, so on an existing install the spelling fix is not a rename: it creates a second Fotoclub Kiekus row beside the stale one, because obsolete Level 1 records are not pruned yet (Photo-Club-Hub#349). The reset key therefore becomes `dataResetPending301b4666`, which wipes the database once at first launch of app 3.0.1 (4666) and reloads it clean; `dataResetPending292b4657` moves to `prevUserDefaultsKeys`. A consuming app must carry the same string in its `Settings.bundle/Root.plist`.

---------------------------------------------------------------------------

### 3.0.0 (GitHub commit 5813872) 09-08-2026

A renumbering release: no library code changed. The public API is identical to 2.11.4, so upgrading from 2.11.x needs no source changes in a consumer.

VERSIONING

* __The release train is retired.__ Up to 2.11.x the three Photo Club Hub repositories shared a `major.minor` prefix, which put the compatibility boundary in the second position and made the conventional `.upToNextMajor` pin unsafe for anyone unaware of the local rule. All three were aligned at 3.0.0 once; from then on their versions float independently. This package now uses plain semantic versioning — MAJOR breaks consumers, MINOR adds public API, PATCH fixes — and that number is a contract. The two apps' `MARKETING_VERSION`s are labels for their users and say nothing about this package (Photo-Club-Hub#808, Data#17).
* Consumers pin `.upToNextMajor(from: "3.0.0")`, the range 3.0.0 ..< 4.0.0 and what Xcode generates by default. The previous advice was `.upToNextMinor(from: "2.11.0")`.
* `PhotoClubHubDataVersion.semver` reads `"3.0.0"`, and its documentation now states the rule: the constant must equal the git tag and is updated in the commit that tags the release.
* __No build number.__ The package produces no artifact to number. A candidate handed to another developer is identified by its commit, which their `Package.resolved` records automatically — version *and* revision (Data#17).

STRUCTURAL

* CI checks the `swift-tools-version` floor before building. `CompileCoreDataModelPlugin` needs 6.1 for the URL-based `PackagePlugin` API; below that SwiftPM reports only "build planning stopped due to build-tool plugin failures", naming neither file nor reason. That cost two red runs in August 2026 (Data#15). The floor is a hard requirement, not a release-train number, and is not to be aligned with the app versions.

DATA

* `root.level1.json`: the town of Fotoclub Optika changed from "Duerne" to "Deurne", aligning the legacy flat file with the live `clubsNL16.level1.json`, where the same fix landed in February 2026 and was swept by the 2.9.2 database reset (`dataResetPending292b4657`) before it could strand a duplicate. The legacy file is still fetched at runtime by installs older than 2.9.0 — from the copy in the Photo-Club-Hub repo, changed in the same pass (29bbaa1) — and those installs never saw that reset. Since `town` is part of `OrganizationID`, they gain a second Fotoclub Optika row that nothing prunes (Photo-Club-Hub#349). That is the class of change deliberately held back for Wanroij in Photo-Club-Hub#810; this one went out unnoticed.

DOCUMENTATION

* README: the "shared release train" section is replaced by a "Versioning" section describing plain semver, the `.upToNextMajor` pin, and why there is no build number.
* CLAUDE.md: the Level 1 entry point is `root_.level1.json`, not `root.level1.json`. The latter is the pre-Include legacy file that no current code path loads, but app versions before 2.9.0 still fetch it from GitHub at runtime, so data fixes those versions should see must be applied there too (Photo-Club-Hub#676).

---------------------------------------------------------------------------

### 2.11.4 (GitHub commit 0d7d09e) 07-08-2026

API

* __Loader sequencing__. New `LevelLoader.loadAllLevels(usedContainer:isBeingTested:useOnlyInBundleFile:)`. Runs one complete load pass — Level 0 awaited to completion, then Level 1, then all fourteen Level 2 club loaders concurrently — and returns only once the last loader has finished. The sequencing and the club list move here from the two apps, which each implemented them separately (Data#12).
* __`Level1JsonReader` no longer global.__ `Level1JsonReader.load(...)` and `Level1JsonReader.init(...)` take a `history:` parameter. It is defaulted, so existing calls compile unchanged.
* Removed `Level1JsonReader.level1History`. Neither app referenced it.
* Include-file cycles for iOS 17. `Level1History` is no longer restricted to iOS 18 / macOS 15.

BEHAVIOR

* Background contexts created for loading always use `mergeByPropertyStoreTrump`. Consuming apps no longer choose: they previously disagreed, and the `Expertise.isSupported` invariant depends on the load sequencing rather than on the merge policy.
* The visited-file guard against Include loops is now one instance per load pass instead of a process-global singleton. A second pass in the same process no longer reports every Level 1 file as a duplicate, and `Model.deleteCoreDataObjects` no longer has to clear it.
* iOS 17 gains real Include cycle detection. It previously only capped nesting depth at 10, because the guard needed `Mutex` (iOS 18+); it now uses `OSAllocatedUnfairLock` (iOS 16+).

STRUCTURAL

* SwiftLint runs on every build, via `Plugins/RunSwiftLint` — the package equivalent of the apps' "Run SwiftLint" build phase, since a package has no `.xcodeproj`.
* New `LevelLoaderTest`: Level 0 saves before any Level 2 loader starts, a full pass downgrades none of Level 0's expertises, and two passes in one process do not trip the visited-file guard.
* 97 tests, up from 86.

DOCUMENTATION

* README: the three-level section now describes `LevelLoader` rather than stating that sequencing is the consuming app's responsibility. New "Linting" section.
* Release notes for the Data package created.

---------------------------------------------------------------------------

Releases before 2.11.4 predate this file. See the git tags and their GitHub release descriptions.
