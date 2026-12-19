//
//  KeyboardIllustration.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import SwiftUI

struct KeyboardIllustration: View {
    private static let topRow: [(String, Color)] = [
        ("Q", .green), ("W", .green), ("E", .red), ("R", .orange),
        ("T", .blue), ("Y", .yellow), ("U", .yellow), ("I", .orange),
        ("O", .green), ("P", .red),
    ]

    private static let middleRow: [(String, Color)] = [
        ("A", .orange), ("S", .red), ("D", .blue), ("F", .yellow),
        ("G", .green), ("H", .orange), ("J", .blue), ("K", .red),
        ("L", .green),
    ]

    private static let bottomRow: [(String, Color)] = [
        ("Z", .blue), ("X", .orange), ("C", .green), ("V", .yellow),
        ("B", .red), ("N", .green), ("M", .orange),
    ]

    var body: some View {
        VStack(spacing: 5) {
            keyRow(Self.topRow)
            keyRow(Self.middleRow)
            keyRow(Self.bottomRow)
            spaceBar
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(white: 0.2))
        )
    }

    private func keyRow(_ keys: [(String, Color)]) -> some View {
        HStack(spacing: 5) {
            ForEach(Array(keys.enumerated()), id: \.offset) { _, key in
                keyView(letter: key.0, color: key.1)
            }
        }
    }

    private func keyView(letter: String, color: Color) -> some View {
        Text(letter)
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: 34, height: 34)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(color)
                    .shadow(color: .black.opacity(0.3), radius: 1, y: 2)
            )
    }

    private var spaceBar: some View {
        Text("space")
            .font(.system(size: 10, weight: .medium, design: .rounded))
            .foregroundStyle(.white.opacity(0.5))
            .frame(width: 160, height: 26)
            .background(
                RoundedRectangle(cornerRadius: 7)
                    .fill(Color(white: 0.35))
                    .shadow(color: .black.opacity(0.3), radius: 1, y: 2)
            )
    }
}

#Preview {
    KeyboardIllustration()
        .padding()
        .background(Color(.systemBackground))
}
