//
//  HomeView.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import SwiftUI

struct HomeView: View {
    let onStartMailJob: () -> Void
    let onOpenSettings: () -> Void

    @State private var isEnvelopeAnimating = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 48) {
                headerSection

                mailJobButton

                Spacer()
            }
            .padding(.top, 60)

            settingsButton
        }
        .onEnterKey(perform: onStartMailJob)
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("カチャリ")
                .font(.system(size: 52, weight: .bold, design: .rounded))

            Text("おしごと しよう！")
                .font(.system(size: 24, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
        }
    }

    private var mailJobButton: some View {
        Button(action: onStartMailJob) {
            VStack(spacing: 20) {
                envelopeIcon

                Text("メールの おしごと")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
            }
            .frame(width: 320, height: 260)
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(.blue.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 32)
                    .strokeBorder(.blue.opacity(0.2), lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .onAppear { isEnvelopeAnimating = true }
    }

    @ViewBuilder
    private var envelopeIcon: some View {
        if #available(iOS 17.0, *) {
            Image(systemName: "envelope.fill")
                .font(.system(size: 80))
                .foregroundStyle(.blue)
                .symbolEffect(.pulse, options: .repeating, isActive: isEnvelopeAnimating)
        } else {
            Image(systemName: "envelope.fill")
                .font(.system(size: 80))
                .foregroundStyle(.blue)
        }
    }

    private var settingsButton: some View {
        VStack {
            HStack {
                Spacer()
                Button(action: onOpenSettings) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(.secondary)
                        .padding(16)
                }
                .simultaneousGesture(
                    LongPressGesture(minimumDuration: 2)
                        .onEnded { _ in onOpenSettings() }
                )
            }
            Spacer()
        }
        .padding(8)
    }
}

#Preview {
    HomeView(onStartMailJob: {}, onOpenSettings: {})
}
