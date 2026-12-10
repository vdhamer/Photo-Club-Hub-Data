//
//  String+containsWordUsingNLPTest.swift
//  Photo Club HubTests
//
//  Created by Peter van den Hamer on 22/02/2025.
//

import Testing
@testable import Photo_Club_Hub_Data

@Suite struct StringContainsWordUsingNLPTest {

    @Test("String contains word") func stringContainsWord() {
        let bigString = "The quick brown fox jumped over the lazy dog."
        let isFound = bigString.containsWordUsingNLP(targetWord: "fox")
        #expect(isFound == true)
    }

    @Test("String doesn't contain word") func stringDoesNotContainWord() {
        let bigString = "The quick brown fox jumped over the lazy dog."
        let isFound = bigString.containsWordUsingNLP(targetWord: "cat")
        #expect(isFound == false)
    }

    @Test("Target string is superset of one of the words") func targetStringTooBig() {
        let bigString = "The quick brown fox jumped over the lazy dog."
        let isFound = bigString.containsWordUsingNLP(targetWord: "dogs")
        #expect(isFound == false)
    }

    @Test("Target string is subset of one of the words") func targetStringTooSmall() {
        let bigString = "The quick brown fox jumped over the lazy dog."
        let isFound = bigString.containsWordUsingNLP(targetWord: "jump")
        #expect(isFound == false)
    }

    @Test("Town absent from the club name") func townAbsent() {
        let isFound = "Fotogroep de Gender".containsWordUsingNLP(targetWord: "Eindhoven")
        #expect(isFound == false)
    }

    @Test("Town only inside a longer word") func townInsideLongerWord() {
        let isFound = "Fotogroep Waalrestraat".containsWordUsingNLP(targetWord: "Waalre")
        #expect(isFound == false)
    }

    // All calls share one tokenizer (Data#130): no answer may depend on the previous call or on calls in parallel.
    // On macOS 15+ this only exercises the `Mutex` path; the iOS 17 lock needs an iOS 17 simulator to be tested.
    @Test("Parallel calls give the same answers as serial calls") func parallelMatchesSerial() async {
        struct Case { let text: String, word: String, expected: Bool }

        let cases: [Case] = [
            Case(text: "Waalre Fotogroep", word: "Waalre", expected: true), // first word
            Case(text: "Fotogroep Waalre", word: "Waalre", expected: true), // last word
            Case(text: "Fotogroep Waalrestraat", word: "Waalre", expected: false), // follows a match
            Case(text: "The quick brown fox jumped over the lazy dog.", word: "fox", expected: true),
            Case(text: "The quick brown fox jumped over the lazy dog.", word: "jump", expected: false),
            Case(text: "Koninklijke Kalmthoutse Fotokring", word: "Kalmthout", expected: false)
        ]
        let serial = cases.map { $0.text.containsWordUsingNLP(targetWord: $0.word) }
        #expect(serial == cases.map(\.expected))

        // 600 child tasks (100 rounds of 6 cases) run in parallel. Each returns true if its answer was wrong.
        let mismatches = await withTaskGroup(of: Bool.self) { group in
            for _ in 0..<100 {
                for testCase in cases {
                    group.addTask { testCase.text.containsWordUsingNLP(targetWord: testCase.word) != testCase.expected }
                }
            }
            // A task group is an AsyncSequence of its child tasks' results, in the order the tasks finish.
            // `reduce` waits for all 600 and folds them into one number, starting from 0: `$0` is the count so far,
            // `$1` is one task's Bool, and each true adds 1. So the group returns the number of wrong answers.
            return await group.reduce(0) { $0 + ($1 ? 1 : 0) }
        }
        #expect(mismatches == 0)
    }

}
