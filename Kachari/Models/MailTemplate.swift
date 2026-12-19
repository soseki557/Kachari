//
//  MailTemplate.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

struct MailTemplate {
    let id: String
    let recipientName: String
    let body: String

    var fullText: String {
        "\(recipientName)へ\n\n\(body)"
    }

    var characterCount: Int {
        fullText.count
    }

    static func random(for recipientName: String) -> MailTemplate {
        let templates: [(id: String, body: String)] = [
            ("short", "だいすき！"),
            ("medium", "きょうも\nおしごと がんばってね！"),
            ("long", "きょうも おしごと おつかれさま！\nはやく かえってきてね\nまってるよ！"),
        ]
        let selected = templates.randomElement()!
        return MailTemplate(
            id: selected.id,
            recipientName: recipientName,
            body: selected.body
        )
    }
}
