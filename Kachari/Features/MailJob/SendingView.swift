//
//  SendingView.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import SwiftUI

struct SendingView: View {
    let isComplete: Bool

    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                ProgressView()
                    .controlSize(.large)
                    .opacity(isComplete ? 0 : 1)

                paperplaneIcon
                    .offset(x: isComplete ? 600 : 0, y: isComplete ? -500 : 0)
                    .rotationEffect(.degrees(isComplete ? -45 : 0))
                    .scaleEffect(isComplete ? 0.2 : 1)

                Text("おくっているよ…")
                    .font(.system(size: 28, weight: .medium, design: .rounded))
                    .opacity(isComplete ? 0 : 1)
            }
            .animation(.easeIn(duration: 0.8), value: isComplete)
        }
    }

    @ViewBuilder
    private var paperplaneIcon: some View {
        if #available(iOS 17.0, *) {
            Image(systemName: "paperplane.fill")
                .font(.system(size: 60))
                .foregroundStyle(.blue)
                .symbolEffect(.pulse, options: .repeating, isActive: !isComplete)
        } else {
            Image(systemName: "paperplane.fill")
                .font(.system(size: 60))
                .foregroundStyle(.blue)
        }
    }
}

#Preview("Sending") {
    SendingView(isComplete: false)
}

#Preview("FlyAway") {
    SendingView(isComplete: true)
}
