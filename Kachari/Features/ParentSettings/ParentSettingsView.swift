//
//  ParentSettingsView.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import SwiftUI

struct ParentSettingsView: View {
    @ObservedObject var model: ParentSettingsModel
    let onDismiss: () -> Void

    @State private var editingRecipient: Recipient?
    @State private var isAddingNew = false

    var body: some View {
        NavigationStack {
            Form {
                Section("おなまえ") {
                    TextField("こどもの なまえ", text: $model.childName)
                }

                Section("おくりさき") {
                    ForEach(model.recipients) { recipient in
                        recipientRow(recipient)
                    }
                    .onDelete { offsets in
                        model.removeRecipients(at: offsets)
                    }

                    Button {
                        isAddingNew = true
                        editingRecipient = Recipient(displayName: "", email: "")
                    } label: {
                        Label("おくりさきを ついか", systemImage: "plus.circle.fill")
                    }
                }
            }
            .navigationTitle("ほごしゃ せってい")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("とじる") {
                        model.save()
                        onDismiss()
                    }
                }
            }
            .sheet(item: $editingRecipient) { recipient in
                RecipientEditView(
                    recipient: recipient,
                    isNew: isAddingNew
                ) { updated in
                    if isAddingNew {
                        model.addRecipient(updated)
                    } else {
                        model.updateRecipient(updated)
                    }
                    editingRecipient = nil
                    isAddingNew = false
                }
            }
        }
    }

    private func recipientRow(_ recipient: Recipient) -> some View {
        Button {
            isAddingNew = false
            editingRecipient = recipient
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(recipient.displayName)
                    .font(.headline)

                if recipient.email.isEmpty {
                    Text("メールアドレス みせってい")
                        .font(.caption)
                        .foregroundStyle(.orange)
                } else {
                    Text(recipient.email)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .foregroundStyle(.primary)
    }
}

private struct RecipientEditView: View {
    @State var recipient: Recipient
    let isNew: Bool
    let onSave: (Recipient) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("なまえ") {
                    TextField("パパ、ママ など", text: $recipient.displayName)
                }

                Section("メールアドレス") {
                    TextField("example@example.com", text: $recipient.email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }
            }
            .navigationTitle(isNew ? "おくりさき ついか" : "おくりさき へんしゅう")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("ほぞん") {
                        onSave(recipient)
                    }
                    .disabled(recipient.displayName.isEmpty)
                }
            }
        }
    }
}

#Preview {
    ParentSettingsView(
        model: ParentSettingsModel(),
        onDismiss: {}
    )
}
