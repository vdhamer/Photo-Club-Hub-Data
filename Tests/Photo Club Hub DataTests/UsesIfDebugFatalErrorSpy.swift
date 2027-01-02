//
//  UsesIfDebugFatalErrorSpy.swift
//  Photo Club Hub DataTests
//
//  Created by Claude Code (guided by Peter van den Hamer) on 02/11/2026.
//

import Testing // for TestTrait and TestScoping
@testable import Photo_Club_Hub_Data

/// Installs an `ifDebugFatalError` spy for the duration of a test, and removes it afterwards.
///
/// The test gets hold of its spy through `UsesIfDebugFatalErrorSpy.spy`:
/// ```swift
/// @Test("Malformed input fires diagnostic", .usesIfDebugFatalErrorSpy)
/// func malformedInput() {
///     let spy = UsesIfDebugFatalErrorSpy.spy
///     // trigger the diagnostic here
///     #expect(spy.messages.contains { $0.contains("expected text") })
/// }
/// ```
///
/// Tests with this trait run one at a time, also across suites (Data#1), because the installed spy is process-global.
/// If two such tests overlapped, one could remove or replace the spy while the other still assumes it still there.
/// The other test's diagnostic would then land in the wrong spy, so its check fails, or reach `fatalError`
/// and abort the entire test run.
/// Tests without this trait still run in parallel with everything.
///
/// What this doesn't cover: while a spy test runs, a diagnostic from an unrelated test running in parallel is recorded
/// in the spy instead of stopping that test. So check for the expected message rather than for a message count.
struct UsesIfDebugFatalErrorSpy: TestTrait, TestScoping {

    /// The spy that the trait installed for the current test.
    /// A test without the trait gets the default value: a spy that isn't installed, so it records nothing.
    @TaskLocal static var spy: any IfDebugFatalErrorSpying = makeIfDebugFatalErrorSpy()

    func provideScope(for test: Test,
                      testCase: Test.Case?,
                      performing function: @Sendable () async throws -> Void) async throws {
        await SpyTestGate.shared.enter()
        do {
            let spy = makeIfDebugFatalErrorSpy()
            installIfDebugFatalErrorSpy(spy)
            defer { removeIfDebugFatalErrorSpy() } // runs before leave(), which lets the next spy test start
            try await Self.$spy.withValue(spy) { try await function() }
        } catch {
            await SpyTestGate.shared.leave()
            throw error
        }
        await SpyTestGate.shared.leave()
    }

}

extension Trait where Self == UsesIfDebugFatalErrorSpy {
    static var usesIfDebugFatalErrorSpy: Self { Self() }
}

/// Lets one test through at a time. The others wait, in order of arrival.
private actor SpyTestGate {

    static let shared = SpyTestGate()

    private var isOccupied: Bool = false
    private var waiting: [CheckedContinuation<Void, Never>] = []

    func enter() async {
        guard isOccupied else {
            isOccupied = true
            return
        }
        await withCheckedContinuation { continuation in
            waiting.append(continuation) // resumed by leave(), which hands the gate over without opening it
        }
    }

    func leave() {
        if waiting.isEmpty {
            isOccupied = false
        } else {
            waiting.removeFirst().resume()
        }
    }

}
