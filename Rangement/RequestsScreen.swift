//
//  RequestsScreen.swift
//  Rangement
//
//  Created by Alexandru Popescu on 24/06/2026.
//

import SwiftUI

struct Request: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let imageName: String
} 

struct RequestsScreen : View {
    let requests: [Request] = [
        Request(title: "Living Room", subtitle: "Needs organizing", imageName: "livingroom"),
        Request(title: "Kitchen", subtitle: "Declutter shelves", imageName: "kitchen"),
        Request(title: "Bedroom", subtitle: "Fold clothes", imageName: "bedroom")
    ]
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(requests) { request in
                    HStack(spacing: 12) {
                        Image(request.imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 90, height: 90)
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                        VStack(alignment: .leading) {
                            Text(request.title)
                                .font(.headline)

                            Text(request.subtitle)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }
                    .padding()
                    .background(.background)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(radius: 2)
                }
                .padding(.horizontal)
            }
        }
        .navigationTitle("Requests")
    }
}

#Preview {
    RequestsScreen()
}
