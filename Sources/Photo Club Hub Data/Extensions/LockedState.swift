//
//  LockedState.swift
//  Photo Club Hub Data
//
//  Created by Claude Code (guided by Peter van den Hamer) on 02/01/2027.
//

import os               // for OSAllocatedUnfairLock (iOS 17 version)
import Synchronization  // for Mutex (iOS 18+ version)

/// State that concurrent tasks share. `withLock` gives one task at a time access to it.
///
/// This only exists because Swift's `Mutex` requires iOS 18, while the package still supports iOS 17.
/// When iOS 17 support is dropped, delete this file and replace `makeLockedState(...)` by `Mutex(...)`.
/// The `withLock` calls can stay as they are.
protocol LockedState<State>: Sendable {
    associatedtype State: Sendable
    func withLock<Result: Sendable>(_ body: @Sendable (inout State) -> Result) -> Result
}

/// Returns the version for the OS that the app is running on.
func makeLockedState<State: Sendable>(_ initialState: State) -> any LockedState<State> {
    if #available(iOS 18, macOS 15, *) {
        LockedState1827(initialState)
    } else {
        LockedState1717(initialState)
    }
}

@available(iOS 18, macOS 15, *)
private final class LockedState1827<State: Sendable>: LockedState {

    private let mutex: Mutex<State>

    init(_ initialState: State) {
        mutex = Mutex(initialState)
    }

    func withLock<Result: Sendable>(_ body: @Sendable (inout State) -> Result) -> Result {
        mutex.withLock { body(&$0) }
    }

}

@available(iOS, obsoleted: 18.0, message: "Please use 'LockedState1827' from iOS 18 onwards")
private final class LockedState1717<State: Sendable>: LockedState {

    private let unfairLock: OSAllocatedUnfairLock<State>

    init(_ initialState: State) {
        unfairLock = OSAllocatedUnfairLock(initialState: initialState)
    }

    func withLock<Result: Sendable>(_ body: @Sendable (inout State) -> Result) -> Result {
        unfairLock.withLock { body(&$0) }
    }

}
