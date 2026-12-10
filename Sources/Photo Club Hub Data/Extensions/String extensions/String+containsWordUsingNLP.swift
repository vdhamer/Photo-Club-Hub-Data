//
//  String+containsWordUsingNLP.swift
//  Photo Club Hub
//
//  Created by Peter van den Hamer on 27/09/2023.
//

import NaturalLanguage  // for NLTokenizer
import os               // for OSAllocatedUnfairLock (iOS 17)
import Synchronization  // for Mutex (iOS 18+)

extension String {

    // One tokenizer serves every call (Data#130). Creating an NLTokenizer costs far more than tokenizing one
    // organization name, and `Organization.fullNameTown` calls this for many organizations on every redraw.
    // NLTokenizer is neither thread-safe nor Sendable, while `fullNameTown` is also read on the loaders' background
    // contexts, so calls take turns through a lock, held for one short string at a time.
    // Swift's `Mutex` needs iOS 18, so iOS 17 uses `OSAllocatedUnfairLock`, whose state the compiler cannot check.
    // Once the package requires iOS 18, delete `legacySharedWordTokenizer` and the `#available` check.
    private static let legacySharedWordTokenizer = OSAllocatedUnfairLock(uncheckedState: NLTokenizer(unit: .word))
    @available(iOS 18, macOS 15, *)
    private static let sharedWordTokenizer = Mutex(NLTokenizer(unit: .word))

    public func containsWordUsingNLP(targetWord: String) -> Bool {
        // Every token is a substring of self, so if targetWord isn't a substring, no token can equal it.
        // Returning early skips the tokenizer and its lock (vdhamer/Photo-Club-Hub#901, Data#113).
        guard contains(targetWord) else { return false }

        if #available(iOS 18, macOS 15, *) {
            return Self.sharedWordTokenizer.withLock { tokenizer in
                containsWord(targetWord, using: tokenizer)
            }
        } else { // iOS 17 only
            return Self.legacySharedWordTokenizer.withLockUnchecked { tokenizer in
                containsWord(targetWord, using: tokenizer)
            }
        }
    }

    // Only call this while holding the lock that owns `tokenizer`.
    private func containsWord(_ targetWord: String, using tokenizer: NLTokenizer) -> Bool {
        tokenizer.string = self
        var foundTarget = false
        tokenizer.enumerateTokens(in: startIndex..<endIndex) { tokenRange, _ in
            foundTarget = self[tokenRange] == targetWord
            return !foundTarget // false stops the enumeration
        }
        return foundTarget
    }
}
