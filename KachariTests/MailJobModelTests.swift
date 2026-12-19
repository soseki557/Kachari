//
//  MailJobModelTests.swift
//  KachariTests
//
//  Created by YOSHiTAK on 2026/08/10.
//

import Foundation
import Testing
@testable import Kachari

private struct SuccessMailService: MailServiceProtocol {
    func send(recipientId: String, messageId: String) async throws {}
}

private struct FailureMailService: MailServiceProtocol {
    func send(recipientId: String, messageId: String) async throws {
        throw URLError(.badServerResponse)
    }
}

private final class SpyMailService: MailServiceProtocol {
    private(set) var capturedRecipientId: String?
    private(set) var capturedMessageId: String?
    private(set) var sendCallCount = 0

    func send(recipientId: String, messageId: String) async throws {
        sendCallCount += 1
        capturedRecipientId = recipientId
        capturedMessageId = messageId
    }
}

struct MailJobModelTests {
    // MARK: - Initial State

    @Test func initialState() {
        let model = MailJobModel(mailService: SuccessMailService())
        #expect(model.phase == .selectRecipient)
        #expect(model.displayedText.isEmpty)
        #expect(model.typingProgress == 0)
        #expect(model.selectedRecipient == nil)
        #expect(!model.shouldShowSpecialAnimation)
    }

    @Test func progressIsZeroBeforeSelectingRecipient() {
        let model = MailJobModel(mailService: SuccessMailService())
        #expect(model.progress == 0)
    }

    @Test func isTypingCompleteIsFalseWithoutTemplate() {
        let model = MailJobModel(mailService: SuccessMailService())
        #expect(!model.isTypingComplete)
    }

    // MARK: - Select Recipient

    @Test func selectRecipientChangesPhaseToTyping() {
        let model = MailJobModel(mailService: SuccessMailService())
        let recipient = Recipient(displayName: "パパ", email: "test@example.com")

        model.selectRecipient(recipient)

        #expect(model.phase == .typing)
        #expect(model.selectedRecipient?.displayName == "パパ")
        #expect(model.displayedText.isEmpty)
        #expect(model.typingProgress == 0)
    }

    // MARK: - Key Press / Typing Progress

    @Test func handleKeyPressAdvancesProgress() {
        let model = MailJobModel(mailService: SuccessMailService())
        model.selectRecipient(Recipient(displayName: "パパ", email: ""))

        model.handleKeyPress()

        #expect(model.typingProgress > 0)
        #expect(!model.displayedText.isEmpty)
    }

    @Test func handleKeyPressDoesNothingWhenNotTyping() {
        let model = MailJobModel(mailService: SuccessMailService())

        model.handleKeyPress()

        #expect(model.typingProgress == 0)
        #expect(model.displayedText.isEmpty)
    }

    @Test func handleKeyPressDoesNothingWhenComplete() {
        let model = MailJobModel(mailService: SuccessMailService())
        model.selectRecipient(Recipient(displayName: "パパ", email: ""))

        while !model.isTypingComplete {
            model.handleKeyPress()
        }
        let finalProgress = model.typingProgress
        let finalText = model.displayedText

        model.handleKeyPress()

        #expect(model.typingProgress == finalProgress)
        #expect(model.displayedText == finalText)
    }

    @Test func typingCompletesAfterSufficientKeyPresses() {
        let model = MailJobModel(mailService: SuccessMailService())
        model.selectRecipient(Recipient(displayName: "パパ", email: ""))

        #expect(!model.isTypingComplete)

        var pressCount = 0
        while !model.isTypingComplete {
            model.handleKeyPress()
            pressCount += 1
            if pressCount > 200 { break }
        }

        #expect(model.isTypingComplete)
        #expect(model.progress == 1.0)
    }

    @Test func progressIncreasesMonotonically() {
        let model = MailJobModel(mailService: SuccessMailService())
        model.selectRecipient(Recipient(displayName: "パパ", email: ""))

        var previousProgress = model.progress
        while !model.isTypingComplete {
            model.handleKeyPress()
            #expect(model.progress >= previousProgress)
            previousProgress = model.progress
        }
    }

    @Test func handleKeyPressSkipsWhitespace() {
        let model = MailJobModel(mailService: SuccessMailService())
        model.selectRecipient(Recipient(displayName: "パパ", email: ""))

        // "パパへ" = 3 characters, followed by "\n\n"
        model.handleKeyPress()
        model.handleKeyPress()
        model.handleKeyPress()

        let progressBefore = model.typingProgress
        model.handleKeyPress()
        let progressAfter = model.typingProgress

        #expect(progressAfter - progressBefore > 1)
    }

    @Test func displayedTextStartsWithRecipientPrefix() {
        let model = MailJobModel(mailService: SuccessMailService())
        model.selectRecipient(Recipient(displayName: "ママ", email: ""))

        while !model.isTypingComplete {
            model.handleKeyPress()
        }

        #expect(model.displayedText.hasPrefix("ママへ\n\n"))
    }

    // MARK: - Send

    @Test func sendSucceeds() async {
        let model = MailJobModel(mailService: SuccessMailService())
        model.selectRecipient(Recipient(displayName: "ママ", email: "test@example.com"))

        await model.send()

        #expect(model.phase == .sent)
    }

    @Test func sendFails() async {
        let model = MailJobModel(mailService: FailureMailService())
        model.selectRecipient(Recipient(displayName: "パパ", email: "test@example.com"))

        await model.send()

        #expect(model.phase == .failed)
    }

    @Test func sendPassesRecipientId() async {
        let spy = SpyMailService()
        let model = MailJobModel(mailService: spy)
        let recipient = Recipient(displayName: "パパ", email: "test@example.com")
        model.selectRecipient(recipient)

        await model.send()

        #expect(spy.capturedRecipientId == recipient.id.uuidString)
    }

    @Test func sendDoesNothingWithoutRecipient() async {
        let spy = SpyMailService()
        let model = MailJobModel(mailService: spy)

        await model.send()

        #expect(spy.sendCallCount == 0)
        #expect(model.phase == .selectRecipient)
    }

    @Test func specialAnimationIsFalseForNonPapa() async {
        let model = MailJobModel(mailService: SuccessMailService())
        model.selectRecipient(Recipient(displayName: "ママ", email: "test@example.com"))

        await model.send()

        #expect(!model.shouldShowSpecialAnimation)
    }

    // MARK: - Retry

    @Test func retryCallsSendAgain() async {
        let spy = SpyMailService()
        let model = MailJobModel(mailService: spy)
        model.selectRecipient(Recipient(displayName: "パパ", email: "test@example.com"))

        await model.send()
        await model.retry()

        #expect(spy.sendCallCount == 2)
    }

    // MARK: - Reset

    @Test func resetClearsAllState() {
        let model = MailJobModel(mailService: SuccessMailService())
        model.selectRecipient(Recipient(displayName: "パパ", email: ""))
        model.handleKeyPress()

        model.reset()

        #expect(model.phase == .selectRecipient)
        #expect(model.selectedRecipient == nil)
        #expect(model.displayedText.isEmpty)
        #expect(model.typingProgress == 0)
        #expect(!model.shouldShowSpecialAnimation)
    }
}
