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

}
