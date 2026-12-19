//
//  RecipientSelectView.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import SwiftUI

struct RecipientSelectView: View {
    let recipients: [Recipient]
    let onSelect: (Recipient) -> Void

    var body: some View {
        VStack(spacing: 48) {
            Text("だれに おくる？")
                .font(.system(size: 40, weight: .bold, design: .rounded))

            HStack(spacing: 40) {
                ForEach(recipients) { recipient in
                    recipientCard(recipient)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .onEnterKey {
            if let first = recipients.first {
                onSelect(first)
            }
        }
    }

    private func recipientCard(_ recipient: Recipient) -> some View {
        Button { onSelect(recipient) } label: {
            VStack(spacing: 16) {
                Image(systemName: recipientIcon(for: recipient.displayName))
                    .font(.system(size: 72))
                    .foregroundStyle(.orange)

                Text(recipient.displayName)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
            }
            .frame(width: 240, height: 220)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(.orange.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28)
                    .strokeBorder(.orange.opacity(0.2), lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }

    private func recipientIcon(for name: String) -> String {
        switch name {
        case "パパ": "figure.stand"
        case "ママ": "figure.wave"
        default: "person.fill"
        }
    }
}

#Preview {
    RecipientSelectView(recipients: Recipient.defaults, onSelect: { _ in })
}
