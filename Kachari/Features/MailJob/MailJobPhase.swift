//
//  MailJobPhase.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

enum MailJobPhase: Hashable {
    case selectRecipient
    case typing
    case sending
    case sendComplete
    case sent
    case failed
}
