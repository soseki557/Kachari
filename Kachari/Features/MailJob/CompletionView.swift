//
//  CompletionView.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import SwiftUI

struct CompletionView: View {
    let recipientName: String
    let showBeardedMan: Bool
    let onDone: () -> Void

    @State private var showCheckmark = false
    @State private var showMessage = false
    @State private var showBeardedManAnimation = false
    @State private var showButton = false
    @State private var starScale: CGFloat = 0

    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            stars

            GeometryReader { geo in
                let isCompact = geo.size.height < 700

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: isCompact ? 20 : 36) {
                        if showCheckmark {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: isCompact ? 80 : 120))
                                .foregroundStyle(.green)
                                .transition(.scale.combined(with: .opacity))
                        }

                        if showMessage {
                            VStack(spacing: 12) {
                                Text("\(recipientName)に おくれたよ！")
                                    .font(.system(size: isCompact ? 26 : 32, weight: .bold, design: .rounded))

                                Text("おしごと かんりょう！")
                                    .font(.system(size: isCompact ? 36 : 48, weight: .heavy, design: .rounded))
                                    .foregroundStyle(.orange)
                            }
                            .transition(.scale(scale: 0.8).combined(with: .opacity))
                        }

                        if showBeardedMan && showBeardedManAnimation {
                            GratefulBeardedManView()
                                .scaleEffect(isCompact ? 0.75 : 1.0)
                                .frame(
                                    height: isCompact ? 150 : nil
                                )
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }

                        if showButton {
                            Button(action: onDone) {
                                Text("もういちど")
                                    .font(.system(size: isCompact ? 24 : 28, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .frame(width: isCompact ? 220 : 260, height: isCompact ? 60 : 72)
                                    .background(
                                        RoundedRectangle(cornerRadius: 24)
                                            .fill(.blue)
                                    )
                            }
                            .buttonStyle(.plain)
                            .transition(.opacity)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: geo.size.height)
                }
            }
        }
        .onAppear { playAnimation() }
        .onEnterKey {
            if showButton { onDone() }
        }
    }

    private var stars: some View {
        GeometryReader { geo in
            ForEach(0..<8, id: \.self) { index in
                Image(systemName: "star.fill")
                    .font(.system(size: CGFloat.random(in: 20...40)))
                    .foregroundStyle([Color.yellow, .orange, .pink, .blue][index % 4])
                    .position(starPosition(index: index, in: geo.size))
                    .scaleEffect(starScale)
                    .opacity(starScale)
            }
        }
    }

    private static let starRelativePositions: [(x: CGFloat, y: CGFloat)] = [
        (0.10, 0.08), (0.90, 0.08),
        (0.05, 0.38), (0.95, 0.38),
        (0.05, 0.62), (0.95, 0.62),
        (0.10, 0.92), (0.90, 0.92),
    ]

    private func starPosition(index: Int, in size: CGSize) -> CGPoint {
        let pos = Self.starRelativePositions[index]
        return CGPoint(x: size.width * pos.x, y: size.height * pos.y)
    }

    private func playAnimation() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
            showCheckmark = true
        }

        withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.6)) {
            starScale = 1
        }

        withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.8)) {
            showMessage = true
        }

        if showBeardedMan {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.3)) {
                showBeardedManAnimation = true
            }
            withAnimation(.easeIn(duration: 0.4).delay(2.5)) {
                showButton = true
            }
        } else {
            withAnimation(.easeIn(duration: 0.4).delay(1.5)) {
                showButton = true
            }
        }
    }
}

#Preview("Normal") {
    CompletionView(recipientName: "パパ", showBeardedMan: false, onDone: {})
}

#Preview("Bearded Man") {
    CompletionView(recipientName: "パパ", showBeardedMan: true, onDone: {})
}
