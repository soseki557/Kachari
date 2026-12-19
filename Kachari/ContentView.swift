//
//  ContentView.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import SwiftUI

struct ContentView: View {
    @State private var screen: AppScreen = .home
    @StateObject private var settingsModel = ParentSettingsModel()

    private let mailService: any MailServiceProtocol = MockMailService()

    var body: some View {
        switch screen {
        case .home:
            HomeView(
                onStartMailJob: { screen = .mailJob },
                onOpenSettings: { screen = .parentSettings }
            )

        case .mailJob:
            MailJobView(
                mailService: mailService,
                recipients: settingsModel.recipients,
                onExit: { screen = .home }
            )

        case .parentSettings:
            ParentSettingsView(
                model: settingsModel,
                onDismiss: { screen = .home }
            )
        }
    }
}

enum AppScreen {
    case home
    case mailJob
    case parentSettings
}

#Preview {
    ContentView()
}
