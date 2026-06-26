//
//  SettingsScreen.swift
//  Rangement
//
//  Created by Alexandru Popescu on 23/06/2026.
//

import SwiftUI

struct SettingsScreen: View {
    @State private var apiKey = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("API Keys") {
                    SecureField(
                        "OpenAI API Key",
                        text: $apiKey
                    )
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .onAppear {
                        apiKey = KeychainManager.load(for: "openai_api_key") ?? ""
                    }
                    .onChange(of: apiKey) { _, newValue in
                        try? KeychainManager.save(newValue, for: "openai_api_key")
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
