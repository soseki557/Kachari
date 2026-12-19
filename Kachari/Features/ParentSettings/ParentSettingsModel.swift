//
//  ParentSettingsModel.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import Combine
import Foundation

final class ParentSettingsModel: ObservableObject {
    @Published var recipients: [Recipient] = []
    @Published var childName: String = ""

    init() {
        load()
    }

    func load() {
        if let data = UserDefaults.standard.data(forKey: "recipients"),
           let saved = try? JSONDecoder().decode([Recipient].self, from: data) {
            recipients = saved
        }
        if recipients.isEmpty {
            recipients = Recipient.defaults
        }
        childName = UserDefaults.standard.string(forKey: "childName") ?? ""
    }

    func save() {
        if let data = try? JSONEncoder().encode(recipients) {
            UserDefaults.standard.set(data, forKey: "recipients")
        }
        UserDefaults.standard.set(childName, forKey: "childName")
    }

    func addRecipient(_ recipient: Recipient) {
        recipients.append(recipient)
        save()
    }

    func updateRecipient(_ recipient: Recipient) {
        guard let index = recipients.firstIndex(where: { $0.id == recipient.id }) else { return }
        recipients[index] = recipient
        save()
    }

    func removeRecipients(at offsets: IndexSet) {
        for index in offsets.sorted().reversed() {
            recipients.remove(at: index)
        }
        if recipients.isEmpty {
            recipients = Recipient.defaults
        }
        save()
    }
}
