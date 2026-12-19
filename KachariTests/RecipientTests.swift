//
//  RecipientTests.swift
//  KachariTests
//
//  Created by YOSHiTAK on 2026/08/10.
//

import Foundation
import Testing
@testable import Kachari

struct RecipientTests {
    @Test func defaultsContainsPapaAndMama() {
        let defaults = Recipient.defaults
        #expect(defaults.count == 2)
        #expect(defaults[0].displayName == "パパ")
        #expect(defaults[1].displayName == "ママ")
    }

    @Test func defaultsHaveEmptyEmails() {
        for recipient in Recipient.defaults {
            #expect(recipient.email.isEmpty)
        }
    }

    @Test func codableRoundTrip() throws {
        let original = Recipient(displayName: "パパ", email: "test@example.com")
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Recipient.self, from: data)
        #expect(decoded.id == original.id)
        #expect(decoded.displayName == original.displayName)
        #expect(decoded.email == original.email)
    }

    @Test func uniqueIds() {
        let r1 = Recipient(displayName: "パパ", email: "")
        let r2 = Recipient(displayName: "パパ", email: "")
        #expect(r1.id != r2.id)
    }

    @Test func hashableConformance() {
        let r1 = Recipient(displayName: "パパ", email: "papa@example.com")
        let r2 = r1
        #expect(r1 == r2)
    }
}
