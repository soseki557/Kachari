//
//  ParentSettingsModelTests.swift
//  KachariTests
//
//  Created by YOSHiTAK on 2026/08/10.
//

import Foundation
import Testing
@testable import Kachari

@Suite(.serialized)
struct ParentSettingsModelTests {
    private func cleanUserDefaults() {
        UserDefaults.standard.removeObject(forKey: "recipients")
        UserDefaults.standard.removeObject(forKey: "childName")
    }

    @Test func loadsDefaultRecipientsWhenEmpty() {
        cleanUserDefaults()
        let model = ParentSettingsModel()
        #expect(model.recipients.count == 2)
        #expect(model.recipients[0].displayName == "パパ")
        #expect(model.recipients[1].displayName == "ママ")
        cleanUserDefaults()
    }

    @Test func addRecipient() {
        cleanUserDefaults()
        let model = ParentSettingsModel()

        model.addRecipient(Recipient(displayName: "おばあちゃん", email: "grandma@example.com"))

        #expect(model.recipients.count == 3)
        #expect(model.recipients.last?.displayName == "おばあちゃん")
        cleanUserDefaults()
    }

    @Test func updateRecipient() {
        cleanUserDefaults()
        let model = ParentSettingsModel()
        var updated = model.recipients[0]
        updated.email = "papa@example.com"

        model.updateRecipient(updated)

        #expect(model.recipients[0].email == "papa@example.com")
        cleanUserDefaults()
    }

    @Test func updateNonExistentRecipientDoesNothing() {
        cleanUserDefaults()
        let model = ParentSettingsModel()

        model.updateRecipient(Recipient(displayName: "unknown", email: ""))

        #expect(model.recipients.count == 2)
        cleanUserDefaults()
    }

    @Test func removeAllRecipientsResetsToDefaults() {
        cleanUserDefaults()
        let model = ParentSettingsModel()

        model.removeRecipients(at: IndexSet([0, 1]))

        #expect(model.recipients.count == 2)
        #expect(model.recipients[0].displayName == "パパ")
        cleanUserDefaults()
    }

    @Test func removeOneRecipient() {
        cleanUserDefaults()
        let model = ParentSettingsModel()

        model.removeRecipients(at: IndexSet(integer: 0))

        #expect(model.recipients.count == 1)
        #expect(model.recipients[0].displayName == "ママ")
        cleanUserDefaults()
    }

    @Test func childNameDefaultsToEmpty() {
        cleanUserDefaults()
        let model = ParentSettingsModel()
        #expect(model.childName.isEmpty)
        cleanUserDefaults()
    }

    @Test func persistsRecipients() {
        cleanUserDefaults()
        let model = ParentSettingsModel()
        model.addRecipient(Recipient(displayName: "おじいちゃん", email: "grandpa@example.com"))

        let reloaded = ParentSettingsModel()

        #expect(reloaded.recipients.count == 3)
        #expect(reloaded.recipients.last?.displayName == "おじいちゃん")
        cleanUserDefaults()
    }

    @Test func persistsChildName() {
        cleanUserDefaults()
        let model = ParentSettingsModel()
        model.childName = "たろう"
        model.save()

        let reloaded = ParentSettingsModel()

        #expect(reloaded.childName == "たろう")
        cleanUserDefaults()
    }
}
