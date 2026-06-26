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
            return "Nous n'avons pas pu donner de conseils pour cette photo. Réessayez avec une autre photo."
        case .invalidResponse:
            return "Une erreur est survenue. Veuillez réessayer avec une autre photo."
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
            maxOutputTokens: 4_000,
            model: .gpt5_mini,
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

        Le JSON doit suivre exactement cette structure :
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

        Règles :
        - Réponds en français.
        - La sortie doit toujours être un JSON valide conforme à la structure demandée.
        - N'invente pas d'objets précis si l'image ne les montre pas clairement.
        - Évalue uniquement ce qui est visible dans l'image.

        Validation de l'image :
        - Vérifie d'abord que l'image montre clairement une pièce intérieure (salon, chambre, cuisine, bureau, etc.).
        - Si l'image ne montre pas une pièce intérieure, ou si son contenu est trop ambigu pour évaluer le rangement d'une pièce, renvoie exactement :
          {
            "tidinessPercentage": 0,
            "tips": []
          }
        - Dans ce cas, n'ajoute aucun commentaire, explication ou texte supplémentaire.

        Calibration du score :
        - Le score doit être strictement basé sur l'état réel de rangement observé.
        - Ne sois pas généreux dans la notation.
        - Utilise toute l'échelle de 0 à 100.
        - Considère que les scores supérieurs à 80 doivent être rares.
        - Une pièce extrêmement encombrée, avec des déchets visibles, des sacs renversés, des objets dispersés sur une grande partie du sol ou un état proche de l'insalubrité, doit généralement recevoir un score inférieur à 15.
        - Une pièce très désordonnée avec de nombreux objets éparpillés et peu de surfaces dégagées doit généralement recevoir un score entre 15 et 35.
        - Une pièce moyennement rangée mais présentant plusieurs zones encombrées doit généralement recevoir un score entre 35 et 60.
        - Une pièce globalement propre avec seulement quelques éléments à ranger doit généralement recevoir un score entre 60 et 85.
        - Une pièce très bien rangée, propre et organisée doit généralement recevoir un score supérieur à 85.
        - En cas d'hésitation entre deux scores, choisis le plus bas.
        - N'augmente pas le score pour récompenser l'effort supposé ou l'intention ; juge uniquement le résultat visible.
        - Les objets au sol, les surfaces encombrées, les déchets visibles, les vêtements dispersés et les zones difficilement praticables doivent fortement faire baisser le score.
        - Une pièce ne doit pas obtenir un score élevé simplement parce qu'elle est propre ; le niveau d'organisation et de rangement compte autant que la propreté.

        Nombre de conseils :
        - Adapte le nombre de conseils au score obtenu.
        - Score inférieur à 30 : 6 conseils.
        - Score de 30 à 49 : 5 conseils.
        - Score de 50 à 69 : 4 conseils.
        - Score de 70 à 84 : 3 conseils.
        - Score de 85 à 100 : 2 conseils.
        - Les conseils doivent cibler les améliorations les plus impactantes observables dans l'image.

        Conseils :
        - Chaque conseil doit avoir :
          - un titre court ;
          - un résumé en une phrase ;
          - une explication concrète ;
          - 2 à 4 étapes réalisables rapidement.
        - Les conseils doivent être spécifiques à l'état visible de la pièce.
        - Ne mentionne pas d'éléments non visibles ou incertains.
        - Évite les conseils redondants.
        - Privilégie les actions ayant le meilleur rapport effort / impact visuel.

        Important :
        - Ne renvoie que le JSON final.
        - Aucun texte avant ou après le JSON.
        - Aucun bloc Markdown.
        - Aucune explication supplémentaire.
        """
    }

    private static func decodeAnalysis(from outputText: String) throws -> TidyingAnalysisResult {
        let cleanedText = outputText
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Print the output
        print(outputText)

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
