//
//  TypingView.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import SwiftUI

struct TypingView: View {
    let recipientName: String
    let displayedText: String
    let progress: Double
    let isComplete: Bool
    let onInput: () -> Void
    let onSend: () -> Void

    @FocusState private var isFocused: Bool
    @State private var cursorVisible = true

    var body: some View {
        Group {
            if #available(iOS 17.0, *) {
                typingContent
                    .focusable()
                    .focused($isFocused)
                    .onKeyPress { keyPress in
                        if !isComplete {
                            onInput()
                        } else if keyPress.key == .return {
                            onSend()
                        }
                        return .handled
                    }
                    .onAppear { isFocused = true }
            } else {
                typingContent
                    .overlay {
                        KeyboardCaptureView { isEnter in
                            if !isComplete {
                                onInput()
                            } else if isEnter {
                                onSend()
                            }
                        }
                        .frame(width: 1, height: 1)
                        .opacity(0)
                    }
            }
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(0.5))
                cursorVisible.toggle()
            }
        }
    }

    private var typingContent: some View {
        VStack(spacing: 0) {
            mailHeader
            messageArea
            Spacer(minLength: 0)
            bottomSection
        }
        .background(Color(.systemBackground))
    }

    private var mailHeader: some View {
        HStack {
            Image(systemName: "envelope.fill")
                .font(.system(size: 20))
                .foregroundStyle(.blue)

            Text("To:")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(.secondary)

            Text(recipientName)
                .font(.system(size: 22, weight: .semibold))

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(Color(.secondarySystemBackground))
    }

    private var messageArea: some View {
        ScrollViewReader { scrollProxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    messageTextWithCursor

                    Color.clear
                        .frame(height: 1)
                        .id("bottom")
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                if !isComplete { onInput() }
            }
            .onChange(of: displayedText) { _ in
                scrollProxy.scrollTo("bottom")
            }
        }
    }

    @ViewBuilder
    private var messageTextWithCursor: some View {
        if !isComplete {
            (Text(displayedText) + Text("｜").foregroundColor(cursorVisible ? .blue : .clear))
                .font(.system(size: 36, weight: .regular, design: .rounded))
        } else {
            Text(displayedText)
                .font(.system(size: 36, weight: .regular, design: .rounded))
        }
    }

    private var bottomSection: some View {
        VStack(spacing: 16) {
            ProgressView(value: progress)
                .tint(.blue)
                .padding(.horizontal, 24)

            if isComplete {
                sendButton
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                typingHint
            }
        }
        .padding(.bottom, 24)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: isComplete)
    }

    private var sendButton: some View {
        Button(action: onSend) {
            HStack(spacing: 12) {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 32))

                Text("おくる")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.blue)
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 24)
    }

    private var typingHint: some View {
        VStack(spacing: 12) {
            Text("キーボードを おしてね")
                .font(.system(size: 20, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)

            KeyboardIllustration()
        }
    }

}

#Preview {
    TypingView(
        recipientName: "パパ",
        displayedText: "パパへ\n\nきょうも",
        progress: 0.5,
        isComplete: false,
        onInput: {},
        onSend: {}
    )
}
