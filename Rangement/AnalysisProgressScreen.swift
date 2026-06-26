//
//  AnalysisProgressScreen.swift
//  Rangement
//
//  Created by Alexandru Popescu on 23/06/2026.
//

import SwiftUI

struct AnalysisProgressScreen: View {
    let loadingDuration: Duration
    let selectedImage: UIImage?

    @State private var currentMessageIndex = 0

    init(selectedImage: UIImage, loadingDuration: Duration = analysisLoadingDuration) {
        self.selectedImage = selectedImage
        self.loadingDuration = loadingDuration
    }

    private let accentColor = Color(red: 0.16, green: 0.39, blue: 0.55)
    private let backgroundColor = Color(red: 0.96, green: 0.97, blue: 0.96)

    private let messages = [
        "Observation de l’espace...",
        "Recherche des zones encombrées...",
        "Analyse de l’organisation...",
        "Préparation de vos recommandations...",
        "Presque terminé..."
    ]

    private var loadingDurationSeconds: Double {
        let components = loadingDuration.components

        return Double(components.seconds)
            + Double(components.attoseconds) / 1_000_000_000_000_000_000
    }

    private var messageIntervalMilliseconds: Int64 {
        let interval = max(
            1.5,
            loadingDurationSeconds / Double(messages.count)
        )

        return Int64(interval * 1_000)
    }

    private var progress: Double {
        Double(currentMessageIndex + 1) / Double(messages.count)
    }

    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                VStack(spacing: 28) {

                    // Replace with your actual image later
                    GeometryReader { geometry in
                        ZStack(alignment: .trailing) {
                            if let selectedImage {
                                Image(uiImage: selectedImage)
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundStyle(accentColor)
//                                    .padding(0)
                                    .frame(
                                        width: geometry.size.width,
                                        height: geometry.size.height
                                    )
//                                    .background(.white)
                                    .clipShape(
                                        RoundedRectangle(
                                            cornerRadius: 24,
                                            style: .continuous
                                        )
                                    )
                            }

                            Rectangle()
                                .fill(.white.opacity(0.75))
                                .frame(
                                    width: geometry.size.width * (1 - progress)
                                )
                                .frame(height: 220)

                        }
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: 24,
                                style: .continuous
                            )
                        )
                        .overlay {
                            RoundedRectangle(
                                cornerRadius: 24,
                                style: .continuous
                            )
                            .strokeBorder(
                                Color.black.opacity(0.05),
                                lineWidth: 1
                            )
                        }
                        .animation(
                            .easeInOut(duration: 0.35),
                            value: progress
                        )
                    }
                    .frame(height: 220)

                    VStack(spacing: 12) {
                        Text("Analyse de votre pièce")
                            .font(
                                .system(
                                    size: 32,
                                    weight: .bold,
                                    design: .rounded
                                )
                            )
                            .multilineTextAlignment(.center)

                        Text(messages[currentMessageIndex])
                            .font(
                                .system(
                                    size: 18,
                                    weight: .medium,
                                    design: .rounded
                                )
                            )
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .contentTransition(.opacity)
                            .id(currentMessageIndex)
                    }
                }
                .padding(.horizontal, 32)

                Spacer()

                Text("Cela ne prendra que quelques secondes.")
                    .font(
                        .system(
                            size: 14,
                            weight: .medium,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(.tertiary)
                    .padding(.bottom, 40)
            }
        }
        .task {
            guard messages.count > 1 else { return }

            for index in 1..<messages.count {
                try? await Task.sleep(
                    for: .milliseconds(messageIntervalMilliseconds)
                )

                guard !Task.isCancelled else { return }

                await MainActor.run {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        currentMessageIndex = index
                    }
                }
            }
        }
    }
}

//#Preview {
//    AnalysisProgressScreen(selectedImage: nil)
//}
