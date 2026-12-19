//
//  Recipient.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import Foundation

struct Recipient: Identifiable, Codable, Hashable {
    var id = UUID()
    var displayName: String
    var email: String

    static let defaults: [Recipient] = [
        Recipient(displayName: "パパ", email: ""),
        Recipient(displayName: "ママ", email: ""),
    ]
}
