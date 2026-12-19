//
//  MailService.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import Foundation

protocol MailServiceProtocol {
    func send(recipientId: String, messageId: String) async throws
}

final class MockMailService: MailServiceProtocol {
    func send(recipientId: String, messageId: String) async throws {
        try await Task.sleep(for: .seconds(2))
    }
}
