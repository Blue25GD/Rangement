//
//  AnalysisProgressScreen.swift
//  Rangement
//
//  Created by Alexandru Popescu on 23/06/2026.
//
import SwiftUI

struct AnalysisProgressScreen: View {
    @State private var isScanning = false
    @State private var pulse = false
    @State private var currentStep = 0

    private let accentColor = Color(red: 0.16, green: 0.39, blue: 0.55)
    private let softBlue = Color(red: 0.56, green: 0.77, blue: 0.91)
    private let backgroundColor = Color(red: 0.96, green: 0.97, blue: 0.96)

    private let steps = [
        "Lecture de l'image",
        "Détection des zones chargées",
        "Calcul du score de rangement",
        "Préparation des conseils"
    ]

    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                heroHeader

                VStack(spacing: 18) {
                    statusPill
                    stepList
                }
                .padding(.horizontal, 24)
                .padding(.top, 34)

                Spacer(minLength: 24)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.05).repeatForever(autoreverses: true)) {
                pulse = true
            }

            withAnimation(.linear(duration: 2.2).repeatForever(autoreverses: false)) {
                isScanning = true
            }
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(700))

                withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                    currentStep = (currentStep + 1) % steps.count
                }
            }
        }
    }

    private var heroHeader: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 30)

            scanBadge
                .frame(maxWidth: .infinity)

            Spacer(minLength: 30)

            VStack(alignment: .leading, spacing: 10) {
                Text("Analyse de votre pièce")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)

                Text("On repère les zones encombrées et les points à améliorer.")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.78))
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
            }
            .padding(.all, 6)
        }
        .padding(.horizontal, 28)
        .padding(.top, 26)
        .padding(.bottom, 34)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 520)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: 0,
                bottomLeadingRadius: 72,
                bottomTrailingRadius: 72,
                topTrailingRadius: 0,
                style: .continuous
            )
            .fill(accentColor)
            .ignoresSafeArea(edges: .top)
        )
    }

    private var scanBadge: some View {
        ZStack {
            ForEach(0..<3) { index in
                Circle()
                    .stroke(.white.opacity(0.18 - Double(index) * 0.04), lineWidth: 1.5)
                    .frame(width: 134 + CGFloat(index * 34), height: 134 + CGFloat(index * 34))
                    .scaleEffect(pulse ? 1.08 : 0.94)
                    .opacity(pulse ? 0.55 : 1)
                    .animation(
                        .easeInOut(duration: 1.2 + Double(index) * 0.18)
                        .repeatForever(autoreverses: true),
                        value: pulse
                    )
            }

            rotatingDots

            Circle()
                .fill(.white)
                .frame(width: 124, height: 124)
                .shadow(color: .black.opacity(0.12), radius: 18, x: 0, y: 10)

            Circle()
                .trim(from: 0.08, to: 0.72)
                .stroke(
                    softBlue,
                    style: StrokeStyle(lineWidth: 7, lineCap: .round)
                )
                .frame(width: 150, height: 150)
                .rotationEffect(.degrees(isScanning ? 360 : 0))

            VStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundStyle(accentColor)
                    .scaleEffect(pulse ? 1.08 : 0.94)

                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(accentColor.opacity(0.18))
                    .frame(width: 48, height: 6)
                    .overlay(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(accentColor)
                            .frame(width: pulse ? 38 : 16, height: 6)
                            .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulse)
                    }
            }
        }
        .frame(height: 220)
    }

    private var rotatingDots: some View {
        ZStack {
            ForEach(0..<6) { index in
                Circle()
                    .fill(index.isMultiple(of: 2) ? softBlue : .white.opacity(0.85))
                    .frame(width: index.isMultiple(of: 2) ? 12 : 8, height: index.isMultiple(of: 2) ? 12 : 8)
                    .offset(y: -92)
                    .rotationEffect(.degrees(Double(index) * 60))
            }
        }
        .rotationEffect(.degrees(isScanning ? 360 : 0))
    }

    private var statusPill: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.12))
                    .frame(width: 48, height: 48)

                Image(systemName: "wand.and.stars")
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(accentColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Analyse en cours")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.black)

                Text(steps[currentStep])
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.gray)
                    .contentTransition(.opacity)
            }

            Spacer()

            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(accentColor)
                .rotationEffect(.degrees(isScanning ? 360 : 0))
        }
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity)
        .frame(height: 78)
        .background(
            Capsule()
                .fill(.white)
                .stroke(Color.gray.opacity(0.24), lineWidth: 1.5)
        )
    }

    private var stepList: some View {
        VStack(spacing: 10) {
            ForEach(steps.indices, id: \.self) { index in
                HStack(spacing: 12) {
                    Image(systemName: index <= currentStep ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(index <= currentStep ? accentColor : Color.gray.opacity(0.35))
                        .contentTransition(.symbolEffect(.replace))

                    Text(steps[index])
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(index == currentStep ? .black : .gray)

                    Spacer()
                }
                .padding(.horizontal, 18)
                .frame(height: 46)
                .background(
                    Capsule()
                        .fill(index == currentStep ? .white : .white.opacity(0.56))
                )
                .scaleEffect(index == currentStep ? 1 : 0.98)
            }
        }
    }
}

#Preview {
    AnalysisProgressScreen()
}
