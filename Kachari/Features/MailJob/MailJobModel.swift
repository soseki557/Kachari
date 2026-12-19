//
//  MailJobModel.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import Combine
import Foundation

final class MailJobModel: ObservableObject {
    @Published private(set) var phase: MailJobPhase = .selectRecipient
    @Published private(set) var displayedText = ""
    @Published private(set) var typingProgress = 0
    @Published private(set) var selectedRecipient: Recipient?
    @Published private(set) var shouldShowSpecialAnimation = false

    var isTypingComplete: Bool {
        guard let template else { return false }
        return typingProgress >= template.characterCount
    }

    var progress: Double {
        guard let template, template.characterCount > 0 else { return 0 }
        return Double(typingProgress) / Double(template.characterCount)
    }

    private var template: MailTemplate?
    private let mailService: any MailServiceProtocol

    init(mailService: any MailServiceProtocol) {
        self.mailService = mailService
    }

    func selectRecipient(_ recipient: Recipient) {
        selectedRecipient = recipient
        template = .random(for: recipient.displayName)
        displayedText = ""
        typingProgress = 0
        phase = .typing
    }

    func handleKeyPress() {
        guard phase == .typing, !isTypingComplete else { return }
        guard let template else { return }

        let fullText = template.fullText
        typingProgress += 1

        while typingProgress < template.characterCount {
            let lastAdded = fullText.index(fullText.startIndex, offsetBy: typingProgress - 1)
            if fullText[lastAdded].isWhitespace {
                typingProgress += 1
            } else {
                break
            }
        }

        let endIndex = fullText.index(fullText.startIndex, offsetBy: typingProgress)
        displayedText = String(fullText[fullText.startIndex..<endIndex])
    }

    func send() async {
        guard let selectedRecipient, let template else { return }
        phase = .sending
        do {
            try await mailService.send(
                recipientId: selectedRecipient.id.uuidString,
                messageId: template.id
            )
            phase = .sendComplete
                shouldShowSpecialAnimation = selectedRecipient.displayName == "パパ" && Int.random(in: 0..<5) == 0
            try? await Task.sleep(for: .seconds(1.2))
            phase = .sent
        } catch {
            phase = .failed
        }
    }

    func retry() async {
        await send()
    }

    func reset() {
        phase = .selectRecipient
        selectedRecipient = nil
        template = nil
        displayedText = ""
        typingProgress = 0
        shouldShowSpecialAnimation = false
    }
}
