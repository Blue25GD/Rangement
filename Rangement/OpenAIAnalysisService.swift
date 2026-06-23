//
//  OpenAIAnalysisService.swift
//  Rangement
//
//  Created by Codex on 23/06/2026.
//

import Foundation
import OpenAI
import UIKit

struct TidyingAnalysisResult: Equatable {
    let tidinessPercentage: Int
    let tips: [TidyingTip]
}

struct TidyingTip: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let summary: String
    let details: String
    let steps: [String]
}

enum OpenAIAnalysisError: LocalizedError {
    case missingAPIKey
    case imageEncodingFailed
    case emptyResponse
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Ajoutez votre clé API OpenAI dans les réglages avant de lancer l'analyse."
        case .imageEncodingFailed:
            return "La photo n'a pas pu être préparée pour l'analyse."
        case .emptyResponse:
            return "ChatGPT n'a pas renvoyé de conseils pour cette photo."
        case .invalidResponse:
            return "La réponse de ChatGPT n'a pas pu être lue. Réessayez avec une autre photo."
        }
    }
}

struct OpenAIAnalysisService {
    private let apiKeyKey = "openai_api_key"

    func analyze(image: UIImage) async throws -> TidyingAnalysisResult {
        guard let apiKey = KeychainManager.load(for: apiKeyKey)?.trimmingCharacters(in: .whitespacesAndNewlines),
              !apiKey.isEmpty
        else {
            throw OpenAIAnalysisError.missingAPIKey
        }

        guard let imageData = image.preparedForOpenAIAnalysis().jpegData(compressionQuality: 0.78) else {
            throw OpenAIAnalysisError.imageEncodingFailed
        }

        let imageBase64 = imageData.base64EncodedString()
        let client = OpenAI(apiKey: apiKey)
        let response = try await client.responses.create(
            input: .input([
                .init(
                    role: .user,
                    content: .content([
                        .inputText(TextInput(text: analysisPrompt)),
                        .inputImage(
                            ImageInput(
                                detail: .low,
                                imageUrl: "data:image/jpeg;base64,\(imageBase64)"
                            )
                        )
                    ])
                )
            ]),
            model: .gpt5_mini,
            maxOutputTokens: 1_200,
            store: false
        )

        guard let outputText = response.outputText?.trimmingCharacters(in: .whitespacesAndNewlines),
              !outputText.isEmpty
        else {
            throw OpenAIAnalysisError.emptyResponse
        }

        return try Self.decodeAnalysis(from: outputText)
    }

    private var analysisPrompt: String {
        """
        Tu es un coach de rangement bienveillant. Analyse la photo de la pièce et renvoie uniquement un JSON valide, sans Markdown.

        Le JSON doit suivre exactement cette structure:
        {
          "tidinessPercentage": 42,
          "tips": [
            {
              "title": "Titre court",
              "summary": "Résumé en une phrase",
              "details": "Explication utile et concrète",
              "steps": ["Étape 1", "Étape 2", "Étape 3"]
            }
          ]
        }

        Règles:
        - Réponds en français.
        - tidinessPercentage est un entier de 0 à 100: 0 signifie très encombré, 100 signifie très bien rangé.
        - Donne 4 à 6 conseils adaptés à ce que tu vois dans l'image.
        - Chaque conseil doit avoir 2 à 4 étapes concrètes et réalisables rapidement.
        - N'invente pas d'objets précis si l'image ne les montre pas clairement.
        """
    }

    private static func decodeAnalysis(from outputText: String) throws -> TidyingAnalysisResult {
        let cleanedText = outputText
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = cleanedText.data(using: .utf8) else {
            throw OpenAIAnalysisError.invalidResponse
        }

        do {
            let decoded = try JSONDecoder().decode(OpenAITidyingAnalysisResponse.self, from: data)
            let tips = decoded.tips.map { tip in
                TidyingTip(
                    title: tip.title.trimmingCharacters(in: .whitespacesAndNewlines),
                    summary: tip.summary.trimmingCharacters(in: .whitespacesAndNewlines),
                    details: tip.details.trimmingCharacters(in: .whitespacesAndNewlines),
                    steps: tip.steps
                        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty }
                )
            }
            .filter { !$0.title.isEmpty && !$0.summary.isEmpty && !$0.details.isEmpty }

            guard !tips.isEmpty else {
                throw OpenAIAnalysisError.emptyResponse
            }

            return TidyingAnalysisResult(
                tidinessPercentage: min(max(decoded.tidinessPercentage, 0), 100),
                tips: tips
            )
        } catch let error as OpenAIAnalysisError {
            throw error
        } catch {
            throw OpenAIAnalysisError.invalidResponse
        }
    }
}

private struct OpenAITidyingAnalysisResponse: Decodable {
    let tidinessPercentage: Int
    let tips: [OpenAITidyingTipResponse]
}

private struct OpenAITidyingTipResponse: Decodable {
    let title: String
    let summary: String
    let details: String
    let steps: [String]
}

private extension UIImage {
    func preparedForOpenAIAnalysis(maxDimension: CGFloat = 1_600) -> UIImage {
        let largestSide = max(size.width, size.height)

        guard largestSide > maxDimension else {
            return self
        }

        let scale = maxDimension / largestSide
        let targetSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: targetSize)

        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}
