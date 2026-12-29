// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Photo Club Hub Data",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "Photo Club Hub Data",
            targets: ["Photo Club Hub Data"])
    ],
    dependencies: [
        .package(url: "https://github.com/SwiftyJSON/SwiftyJSON.git", from: "5.0.2"),
        // Used to compare websites (`URL.canonicalString`). While 0.x, a MINOR version can break source compatibility.
        .package(url: "https://github.com/karwa/swift-url", .upToNextMinor(from: "0.4.2"))
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "Photo Club Hub Data",
            dependencies: ["SwiftyJSON", .product(name: "WebURL", package: "swift-url")],
            exclude: [
                // Handed to momc by the CompileCoreDataModel plugin, which finds it on disk rather than
                // through the manifest. Without this exclusion Xcode ALSO applies its built-in
                // .xcdatamodeld build rule, and the two producers of Photo_Club_Hub.momd collide with
                // "error: Multiple commands produce ... Photo_Club_Hub.momd".
                "Model/Photo_Club_Hub.xcdatamodeld",

                // Core Data Model Editor state (the colors used when it renders the model as a
                // diagram). Tool-managed, kept in git, but no reason to ship it in the bundle.
                // The per-version ConfigurationColors.json/EntityColors.json files live inside the
                // .xcdatamodeld and are already covered by the exclusion above; this one sits loose
                // in Model/, so it needs its own entry.
                "Model/ConfigurationColors"
            ],
            resources: [
                // copying can probably also be done with a single copy command at directory level
                .copy("JSON/root.level0.json"),

                .copy("JSON/clubsBE.level1.json"),
                .copy("JSON/clubsBE-Antwerpen.level1.json"),
                .copy("JSON/clubsBE-Brussel.level1.json"),
                .copy("JSON/clubsBE-Limburg.level1.json"),
                .copy("JSON/clubsBE-OostVlaanderen.level1.json"),
                .copy("JSON/clubsBE-VlaamsBrabant.level1.json"),
                .copy("JSON/clubsBE-WestVlaanderen.level1.json"),
                .copy("JSON/clubsLU.level1.json"),
                .copy("JSON/clubsNL.level1.json"),
                .copy("JSON/clubsNL01.level1.json"),
                .copy("JSON/clubsNL02.level1.json"),
                .copy("JSON/clubsNL03.level1.json"),
                .copy("JSON/clubsNL04.level1.json"),
                .copy("JSON/clubsNL05.level1.json"),
                .copy("JSON/clubsNL06.level1.json"),
                .copy("JSON/clubsNL07.level1.json"),
                .copy("JSON/clubsNL08.level1.json"),
                .copy("JSON/clubsNL09.level1.json"),
                .copy("JSON/clubsNL10.level1.json"),
                .copy("JSON/clubsNL11.level1.json"),
                .copy("JSON/clubsNL12.level1.json"),
                .copy("JSON/clubsNL14.level1.json"),
                .copy("JSON/clubsNL15.level1.json"),
                .copy("JSON/clubsNL16.level1.json"),
                .copy("JSON/clubsNL17.level1.json"),
                .copy("JSON/templates.level1.json"),
                .copy("JSON/TemplateMax.level1.json"),
                .copy("JSON/TemplateMin.level1.json"),
                .copy("JSON/TemplateOutlaws.level1.json"),
                .copy("JSON/museums.level1.json"),
                .copy("JSON/museumsAU.level1.json"),
                .copy("JSON/museumsCN.level1.json"),
                .copy("JSON/museumsDE.level1.json"),
                .copy("JSON/museumsGB.level1.json"),
                .copy("JSON/museumsJP.level1.json"),
                .copy("JSON/museumsNL.level1.json"),
                .copy("JSON/museumsUS.level1.json"),
                .copy("JSON/root.level1.json"),
                .copy("JSON/root_.level1.json"),

                .copy("JSON/fcVeghel.level2.json"),
                .copy("JSON/fgDeGender.level2.json"),
                .copy("JSON/fgWaalre.level2.json"),
                .copy("JSON/fcBellusImago.level2.json"),
                .copy("JSON/fcEricamera.level2.json"),
                .copy("JSON/fcDenDungen.level2.json"),
                .copy("JSON/Persoonlijk16.level2.json"),
                .copy("JSON/fgOirschot.level2.json"),
                .copy("JSON/fkGestel.level2.json"),
                .copy("JSON/ffcShot71.level2.json"),
                .copy("JSON/fegGemert.level2.json"),

                .copy("JSON/Persoonlijk03.level2.json"),

                // following are behind a switch in Photo Club Hub iOS app
                .copy("JSON/TemplateMin.level2.json"),
                .copy("JSON/TemplateMax.level2.json"),
                .copy("JSON/TemplateOutlaws.level2.json"),
                .process("PhotoClubHubData.xcstrings")
            ],
            plugins: [
                "CompileCoreDataModel", // turns Model/*.xcdatamodeld into a .momd in the resource bundle
                "RunSwiftLint" // lints on every build, like the apps' "Run SwiftLint" build phase
            ]
        ),
        .testTarget(
            name: "Photo Club Hub DataTests",
            dependencies: ["Photo Club Hub Data"],
            resources: [
                // A fixture must never share its name with a production JSON file: the loader looks in the
                // package's own bundle first, so the production copy would be read instead of the fixture.
                // Hence rootTest, fgDeGenderTest, and so on. See "Tests run against frozen data" in README.md.
                .copy("JSON/Level0/abstractExpertiseTest.level0.json"),
                .copy("JSON/Level0/emptyTest.level0.json"),
                .copy("JSON/Level0/expertiseMissingIdStringTest.level0.json"),
                .copy("JSON/Level0/garbageTest.level0.json"),
                .copy("JSON/Level0/languageTest.level0.json"),
                .copy("JSON/Level0/languagesTest.level0.json"),
                .copy("JSON/Level0/languageWithdrawnTest.level0.json"),
                .copy("JSON/Level0/rootTest.level0.json"),
                .copy("JSON/Level1/IncludeChildTest.level1.json"),
                .copy("JSON/Level1/IncludeDottedParentTest.level1.json"),
                .copy("JSON/Level1/IncludeParentTest.level1.json"),
                .copy("JSON/Level1/TemplateFlagBadTest.level1.json"),
                .copy("JSON/Level1/TemplateFlagChangedTest.level1.json"),
                .copy("JSON/Level1/TemplateFlagTest.level1.json"),
                .copy("JSON/Level1/afd99.XX.clubsTest.level1.json"),
                .copy("JSON/Level1/clubTemplatesTest.level1.json"),
                .copy("JSON/Level1/coordinatesMissingTest.level1.json"),
                .copy("JSON/Level1/garbageTest.level1.json"),
                .copy("JSON/Level1/logbookBadEntriesTest.level1.json"),
                .copy("JSON/Level1/logbookChangedTest.level1.json"),
                .copy("JSON/Level1/logbookTest.level1.json"),
                .copy("JSON/Level1/luSpecificTest.level1.json"),
                .copy("JSON/Level1/minimumVersionBadTest.level1.json"),
                .copy("JSON/Level1/minimumVersionHighTest.level1.json"),
                .copy("JSON/Level1/minimumVersionLowTest.level1.json"),
                .copy("JSON/Level1/minimumVersionParentTest.level1.json"),
                .copy("JSON/Level1/misplacedTemplateTest.level1.json"),
                .copy("JSON/Level1/museumsTest.level1.json"),
                .copy("JSON/Level1/recursionATest.level1.json"),
                .copy("JSON/Level1/recursionBTest.level1.json"),
                .copy("JSON/Level1/truncatedTest.level1.json"),
                .copy("JSON/Level2/TemplateMaxTest.level2.json"),
                .copy("JSON/Level2/TemplateMinTest.level2.json"),
                .copy("JSON/Level2/fgDeGenderTest.level2.json"),
                .copy("JSON/Level2/fgWaalreTest.level2.json"),
                .copy("JSON/Level2/garbageTest.level2.json"),
                .copy("JSON/Level2/logbookKeysTest.level2.json"),
                .copy("JSON/Level2/missingIdPlusTest.level2.json"),
                .copy("JSON/Level2/templateClubTest.level2.json")
            ]
        ),
        .plugin(
            name: "CompileCoreDataModel",
            capability: .buildTool()
        ),
        .plugin(
            name: "RunSwiftLint",
            capability: .buildTool()
        )
    ]
)
