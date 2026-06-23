//
//  StartScreen.swift
//  Rangement
//
//  Created by Alexandru Popescu on 23/06/2026.
//

import SwiftUI
import PhotosUI
import UIKit

struct StartScreen: View {
    @Binding var selectedImage: UIImage?
    @Binding var selectedItem: PhotosPickerItem?

    @State private var showCamera = false

    private let accentColor = Color(red: 0.16, green: 0.39, blue: 0.55)
    private let softBlue = Color(red: 0.56, green: 0.77, blue: 0.91)
    private let cameraAvailable = UIImagePickerController.isSourceTypeAvailable(.camera)

    var body: some View {
        ZStack {
            Color(red: 0.96, green: 0.97, blue: 0.96)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                heroHeader

                VStack(spacing: 18) {
                    captureButton
                    libraryPicker
                }
                .padding(.horizontal, 24)
                .padding(.top, 34)

                Spacer(minLength: 24)
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraPicker(image: $selectedImage)
        }
    }

    private var heroHeader: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Rangement")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)

                    Text("Step 1 of 3")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.top, 30)
                }

                Spacer()

                Text("📸")
                    .font(.system(size: 42))
                    .frame(width: 78, height: 78)
                    .background(Circle().fill(softBlue))
                    .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 8)
            }

            Spacer(minLength: 28)

            ZStack {
                Circle()
                    .fill(.white)
                    .frame(width: 124, height: 124)
                    .shadow(color: .black.opacity(0.12), radius: 18, x: 0, y: 10)

                VStack(spacing: 8) {
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 42, weight: .semibold))
                        .foregroundStyle(accentColor)

                    Text("Scan")
                        .font(.system(size: 21, weight: .bold, design: .rounded))
                        .foregroundStyle(accentColor)
                }
            }
            .frame(maxWidth: .infinity)

            Spacer(minLength: 34)

            Text("Take a photo of your room")
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .padding(.bottom, 8)

            Text("We will analyze the image and help you spot what to tidy first.")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.82))
                .lineSpacing(3)
                .padding(.bottom, 8)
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

    private var captureButton: some View {
        Button {
            showCamera = true
        } label: {
            HStack(spacing: 16) {
                Image(systemName: "camera.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 3) {
                    Text("Take Photo")
                        .font(.system(size: 22, weight: .bold, design: .rounded))

                    Text(cameraAvailable ? "Use your camera" : "Camera unavailable")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.72))
                }

                Spacer()

                Image(systemName: "arrow.right")
                    .font(.system(size: 18, weight: .bold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
            .frame(height: 78)
            .background(Capsule().fill(Color.black))
        }
        .disabled(!cameraAvailable)
        .opacity(cameraAvailable ? 1 : 0.45)
    }

    private var libraryPicker: some View {
        PhotosPicker(
            selection: $selectedItem,
            matching: .images
        ) {
            HStack(spacing: 16) {
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(accentColor)
                    .frame(width: 32)

                Text("Choose from Library")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.gray)

                Spacer()
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
            .frame(height: 78)
            .background(
                Capsule()
                    .fill(.white)
                    .stroke(Color.gray.opacity(0.24), lineWidth: 1.5)
            )
        }
    }
}

#Preview {
    @Previewable @State var selectedImage: UIImage?
    @Previewable @State var selectedItem: PhotosPickerItem?

    StartScreen(
        selectedImage: $selectedImage,
        selectedItem: $selectedItem
    )
}
