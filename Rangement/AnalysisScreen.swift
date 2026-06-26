import SwiftUI

struct AnalysisScreen: View {
    let selectedImage: UIImage?
    let analysisResult: TidyingAnalysisResult?
    let analysisError: String?

    @State private var showTips = false
    @State private var progressCircleHasAppeared = false
    @State private var animatedProgress = 0.0

    private var percentage: Int {
        analysisResult?.tidinessPercentage ?? 0
    }

    private var tips: [TidyingTip] {
        analysisResult?.tips ?? []
    }
    
    private var progressColor: Color {
        switch percentage {
        case 0..<50:
            return .red
        case 50..<80:
            return .orange
        default:
            return .green
        }
    }

    var body: some View {
        VStack(spacing: 28) {
            if let selectedImage {
                Image(uiImage: selectedImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .padding(.top)
            } else {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 220)
                    .overlay {
                        Image(systemName: "photo")
                            .font(.system(size: 50))
                            .foregroundStyle(.gray)
                    }
                    .padding(.top)
            }

            Text(analysisError == nil ? "Analyse terminée!" : "Analyse incomplète")
                .font(.largeTitle)
                .fontWeight(.bold)

            if let analysisError {
                errorMessage(analysisError)
            } else {
                progressCircle
            }

            Spacer()

            Button {
                showTips = true
            } label: {
                Text("Voir les astuces")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .disabled(tips.isEmpty)
            .opacity(tips.isEmpty ? 0.45 : 1)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
        .sheet(isPresented: $showTips) {
            TidyingTipsSheet(tips: tips)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private var progressCircle: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.25), lineWidth: 16)

            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    AngularGradient(
                        colors: [
                                        progressColor.opacity(0.7),
                                        progressColor,
                                        progressColor.opacity(0.85),
                                        progressColor.opacity(0.7)
                                    ],
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(
                        lineWidth: 16,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: .red.opacity(progressCircleHasAppeared ? 0.35 : 0), radius: 10, x: 0, y: 4)

            VStack(spacing: 2) {
                Text("\(percentage)%")
                    .font(.system(size: 48, weight: .bold))

                Text("Rangement")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 200, height: 200)
        .scaleEffect(progressCircleHasAppeared ? 1 : 0.35)
        .opacity(progressCircleHasAppeared ? 1 : 0)
        .onAppear {
            animatedProgress = 0

            withAnimation(.spring(response: 0.58, dampingFraction: 0.58, blendDuration: 0.12)) {
                progressCircleHasAppeared = true
            }

            withAnimation(.easeOut(duration: 1.15).delay(0.18)) {
                animatedProgress = Double(percentage) / 100
            }
        }
    }

    private func errorMessage(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(.orange)

            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.gray.opacity(0.12))
        )
    }
}

private struct TidyingTipsSheet: View {
    let tips: [TidyingTip]

    var body: some View {
        NavigationStack {
            List(Array(tips.enumerated()), id: \.element.id) { index, tip in
                NavigationLink {
                    TidyingTipDetailView(tip: tip, tipNumber: index + 1)
                } label: {
                    HStack(alignment: .top, spacing: 14) {
                        Text("\(index + 1)")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.blue))

                        VStack(alignment: .leading, spacing: 5) {
                            Text(tip.title)
                                .font(.body)
                                .foregroundStyle(.primary)
                                .fixedSize(horizontal: false, vertical: true)

                            Text(tip.summary)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.top, 5)
                    }
                    .padding(.vertical, 6)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Astuces")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct TidyingTipDetailView: View {
    let tip: TidyingTip
    let tipNumber: Int

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Astuce \(tipNumber)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.blue)

                VStack(alignment: .leading, spacing: 10) {
                    Text(tip.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(tip.details)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: 14) {
                    Text("Étapes")
                        .font(.headline)

                    ForEach(Array(tip.steps.enumerated()), id: \.offset) { _, step in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                                .foregroundStyle(.blue)

                            Text(step)
                                .font(.body)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(tip.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    AnalysisScreen(
        selectedImage: nil,
        analysisResult: TidyingAnalysisResult(
            tidinessPercentage: 64,
            tips: [
                TidyingTip(
                    title: "Regroupez les objets visibles",
                    summary: "Commencez par les piles les plus faciles à déplacer.",
                    details: "Un premier tri rapide donne de la place pour organiser le reste sans déplacer les mêmes objets plusieurs fois.",
                    steps: ["Préparez un panier", "Rassemblez les objets similaires", "Rangez chaque groupe à sa place"]
                )
            ]
        ),
        analysisError: nil
    )
}
