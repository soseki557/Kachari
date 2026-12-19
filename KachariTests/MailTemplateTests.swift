//
//  MailTemplateTests.swift
//  KachariTests
//
//  Created by YOSHiTAK on 2026/08/10.
//

import Testing
@testable import Kachari

struct MailTemplateTests {
    @Test func fullTextFormat() {
        let template = MailTemplate(id: "test", recipientName: "パパ", body: "だいすき！")
        #expect(template.fullText == "パパへ\n\nだいすき！")
    }

    @Test func characterCountMatchesFullText() {
        let template = MailTemplate(id: "test", recipientName: "ママ", body: "がんばって！")
        #expect(template.characterCount == template.fullText.count)
    }

    @Test func randomTemplateUsesRecipientName() {
        let template = MailTemplate.random(for: "ママ")
        #expect(template.recipientName == "ママ")
        #expect(template.fullText.hasPrefix("ママへ\n\n"))
    }

    @Test func randomTemplateHasNonEmptyIdAndBody() {
        let template = MailTemplate.random(for: "パパ")
        #expect(!template.id.isEmpty)
        #expect(!template.body.isEmpty)
    }

    @Test func characterCountIsPositive() {
        let template = MailTemplate.random(for: "パパ")
        #expect(template.characterCount > 0)
    }
}
