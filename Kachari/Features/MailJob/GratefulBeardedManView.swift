//
//  GratefulBeardedManView.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import SwiftUI

struct GratefulBeardedManView: View {
    @State private var wobble = false
    @State private var showBubble = false
    @State private var waveArm = false

    var body: some View {
        VStack(spacing: 4) {
            if showBubble {
                speechBubble
                    .transition(.scale(scale: 0.5).combined(with: .opacity))
            }

            character
        }
        .task {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                showBubble = true
            }
            wobble = true
            waveArm = true
        }
    }

    private var speechBubble: some View {
        Text("ありがとう！")
            .font(.system(size: 22, weight: .bold, design: .rounded))
            .foregroundStyle(.orange)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(.white)
                    .shadow(color: .black.opacity(0.1), radius: 6, y: 3)
            )
    }

    private var character: some View {
        ZStack {
            torso
            face
            leftArm
            rightArm
        }
        .frame(width: 160, height: 160)
        .rotationEffect(.degrees(wobble ? 3 : -3))
        .animation(.easeInOut(duration: 0.4).repeatForever(autoreverses: true), value: wobble)
    }

    private var face: some View {
        ZStack {
            Circle()
                .fill(Color(red: 1.0, green: 0.87, blue: 0.74))
                .frame(width: 100, height: 100)

            HStack(spacing: 22) {
                happyEye
                happyEye
            }
            .offset(y: -12)

            beard
                .offset(y: 18)
        }
    }

    private var happyEye: some View {
        HappyEyeShape()
            .stroke(.black, style: StrokeStyle(lineWidth: 3, lineCap: .round))
            .frame(width: 14, height: 7)
    }

    private var beard: some View {
        BeardShape()
            .fill(Color(red: 0.4, green: 0.26, blue: 0.13))
            .frame(width: 75, height: 40)
    }

    private var torso: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(.blue.opacity(0.8))
            .frame(width: 70, height: 36)
            .offset(y: 58)
    }

    private var leftArm: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color(red: 1.0, green: 0.87, blue: 0.74))
            .frame(width: 14, height: 36)
            .rotationEffect(.degrees(35))
            .offset(x: -52, y: 30)
    }

    private var rightArm: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color(red: 1.0, green: 0.87, blue: 0.74))
            .frame(width: 14, height: 36)
            .rotationEffect(.degrees(waveArm ? -50 : -20))
            .animation(.easeInOut(duration: 0.35).repeatForever(autoreverses: true), value: waveArm)
            .offset(x: 52, y: 26)
    }
}

private struct HappyEyeShape: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 0, y: rect.maxY))
            path.addQuadCurve(
                to: CGPoint(x: rect.maxX, y: rect.maxY),
                control: CGPoint(x: rect.midX, y: 0)
            )
        }
    }
}

private struct BeardShape: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: rect.maxX, y: 0))
            path.addCurve(
                to: CGPoint(x: rect.midX, y: rect.maxY),
                control1: CGPoint(x: rect.maxX, y: rect.maxY * 0.7),
                control2: CGPoint(x: rect.midX + rect.width * 0.2, y: rect.maxY)
            )
            path.addCurve(
                to: CGPoint(x: 0, y: 0),
                control1: CGPoint(x: rect.midX - rect.width * 0.2, y: rect.maxY),
                control2: CGPoint(x: 0, y: rect.maxY * 0.7)
            )
        }
    }
}

#Preview {
    GratefulBeardedManView()
        .padding()
}
