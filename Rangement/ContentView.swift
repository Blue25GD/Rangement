//
//  ContentView.swift
//  Rangement
//
//  Created by Alexandru Popescu on 23/06/2026.
//

import SwiftUI
import PhotosUI
import SwiftData

let analysisLoadingDuration: Duration = .seconds(25)

struct ContentView: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?

    @State private var showProgressScreen = false
    @State private var navigateToAnalysis = false

    @State private var analysisResult: TidyingAnalysisResult?
    @State private var analysisError: String?
    @State private var analysisTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            ZStack {
                if showProgressScreen {
                    AnalysisProgressScreen(
                        selectedImage: selectedImage!,
                        loadingDuration: analysisLoadingDuration
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                } else {
                    StartScreen(
                        selectedImage: $selectedImage,
                        selectedItem: $selectedItem
                    )
                    .transition(.opacity)
                    .onChange(of: selectedImage) { _, newImage in
                        guard let newImage else { return }
                        startAnalysis(for: newImage)
                    }
                    .onChange(of: selectedItem) { _, newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self),
                               let image = UIImage(data: data) {
                                await MainActor.run {
                                    selectedImage = image
                                }
                            }
                        }
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToAnalysis) {
                AnalysisScreen(
                    selectedImage: selectedImage,
                    analysisResult: analysisResult,
                    analysisError: analysisError
                )
                .onDisappear {
                    resetState()
                }
            }
            .animation(.easeInOut(duration: 0.65), value: showProgressScreen)
            .onDisappear {
                analysisTask?.cancel()
            }
        }
    }

    private func startAnalysis(for image: UIImage) {
        analysisTask?.cancel()

        analysisResult = nil
        analysisError = nil
        navigateToAnalysis = false

        withAnimation(.easeInOut(duration: 0.35)) {
            showProgressScreen = true
        }

        analysisTask = Task { @MainActor in
            let service = OpenAIAnalysisService()
            let startedAt = Date()

            do {
                let result = try await service.analyze(image: image)

                await waitForMinimumLoadingTime(startedAt: startedAt)

                guard !Task.isCancelled else { return }

                analysisResult = result
                analysisError = nil

                showCompletedAnalysis()
            } catch {
                await waitForMinimumLoadingTime(startedAt: startedAt)

                guard !Task.isCancelled else { return }

                analysisResult = nil
                analysisError = error.localizedDescription

                showCompletedAnalysis()
            }
        }
    }

    private func waitForMinimumLoadingTime(startedAt: Date) async {
        let elapsed = Date().timeIntervalSince(startedAt)
        let minimumSeconds = analysisLoadingDuration.secondsValue
        let remainingSeconds = max(0, minimumSeconds - elapsed)

        guard remainingSeconds > 0 else {
            return
        }

        try? await Task.sleep(for: .seconds(remainingSeconds))
    }

    @MainActor
    private func showCompletedAnalysis() {
        withAnimation(.easeInOut(duration: 0.65)) {
            showProgressScreen = false
        }

        navigateToAnalysis = true
    }

    private func resetState() {
        selectedImage = nil
        selectedItem = nil
        analysisResult = nil
        analysisError = nil
        showProgressScreen = false
    }
}

private extension Duration {
    var secondsValue: Double {
        let durationComponents = components

        return Double(durationComponents.seconds)
        + Double(durationComponents.attoseconds)
        / 1_000_000_000_000_000_000
    }
}

#Preview {
    ContentView()
}
