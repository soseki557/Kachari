//
//  MailJobView.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import SwiftUI

struct MailJobView: View {
    @StateObject private var model: MailJobModel
    let recipients: [Recipient]
    let onExit: () -> Void

    init(mailService: any MailServiceProtocol, recipients: [Recipient], onExit: @escaping () -> Void) {
        self._model = StateObject(wrappedValue: MailJobModel(mailService: mailService))
        self.recipients = recipients
        self.onExit = onExit
    }

    var body: some View {
        ZStack {
            switch model.phase {
            case .selectRecipient:
                RecipientSelectView(recipients: recipients) { recipient in
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        model.selectRecipient(recipient)
                    }
                }
                .transition(.opacity)

            case .typing:
                TypingView(
                    recipientName: model.selectedRecipient?.displayName ?? "",
                    displayedText: model.displayedText,
                    progress: model.progress,
                    isComplete: model.isTypingComplete,
                    onInput: { model.handleKeyPress() },
                    onSend: {
                        Task { await model.send() }
                    }
                )
                .transition(.move(edge: .trailing))

            case .sending, .sendComplete:
                SendingView(isComplete: model.phase == .sendComplete)

            case .sent:
                CompletionView(
                    recipientName: model.selectedRecipient?.displayName ?? "",
                    showBeardedMan: model.shouldShowSpecialAnimation,
                    onDone: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            model.reset()
                            onExit()
                        }
                    }
                )
                .transition(.scale(scale: 0.9).combined(with: .opacity))

            case .failed:
                failedView
                    .transition(.opacity)
            }
        }
    }

    private var failedView: some View {
        VStack(spacing: 32) {
            Image(systemName: "cloud.rain.fill")
                .font(.system(size: 80))
                .foregroundStyle(.gray)

            Text("うまく おくれなかったよ")
                .font(.system(size: 32, weight: .bold, design: .rounded))

            Button {
                Task { await model.retry() }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 24))
                    Text("もういちど やってみよう")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                }
                .foregroundStyle(.white)
                .frame(width: 340, height: 72)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.blue)
                )
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .onEnterKey {
            Task { await model.retry() }
        }
    }
}

#Preview {
    MailJobView(
        mailService: MockMailService(),
        recipients: Recipient.defaults,
        onExit: {}
    )
}
