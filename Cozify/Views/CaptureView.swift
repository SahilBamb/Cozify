import SwiftUI

struct CaptureView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedImages: [UIImage] = []
    @State private var showCamera = false
    @State private var showPhotoLibrary = false
    @State private var appearAnimation = false
    @State private var cameraImage: UIImage?
    @StateObject private var roomScanner = RoomScanner()
    @State private var showRoomScanner = false

    private let maxImages = 3

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        appState.currentScreen = .home
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Back")
                            .font(CozyTheme.bodyFont(size: 16, weight: .medium))
                    }
                    .foregroundColor(CozyTheme.espresso)
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 8)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Text("Capture Your Space")
                            .font(CozyTheme.serifFont(size: 28, weight: .bold))
                            .foregroundColor(CozyTheme.espresso)
                        Text("add up to \(maxImages) photos for a richer analysis")
                            .font(CozyTheme.serifFont(size: 16))
                            .foregroundColor(CozyTheme.walnutBrown.opacity(0.7))
                            .italic()
                    }
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 15)

                    if selectedImages.isEmpty {
                        emptyPlaceholder
                            .padding(.horizontal, 24)
                            .transition(.opacity)
                    } else {
                        imageGallery
                            .transition(.scale(scale: 0.92).combined(with: .opacity))
                    }

                    VStack(spacing: 14) {
                        if selectedImages.count < maxImages {
                            HStack(spacing: 14) {
                                captureOption(
                                    icon: "camera.fill",
                                    title: "Camera",
                                    tint: CozyTheme.amberHearth
                                ) {
                                    showCamera = true
                                }

                                captureOption(
                                    icon: "photo.on.rectangle",
                                    title: "Library",
                                    tint: CozyTheme.mossGreen
                                ) {
                                    showPhotoLibrary = true
                                }
                            }
                        }

                        if RoomScanner.isLiDARAvailable {
                            scanRoomButton
                        }

                        if !selectedImages.isEmpty {
                            CozyButton(title: "Make It Cozy", icon: "wand.and.stars") {
                                appState.capturedImages = selectedImages
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                                    appState.currentScreen = .stylePicker(selectedImages[0])
                                }
                            }
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                    .padding(.horizontal, 24)
                    .animation(.spring(response: 0.45, dampingFraction: 0.8), value: selectedImages.count)
                }
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showCamera) {
            ImagePicker(image: $cameraImage, sourceType: .camera)
                .ignoresSafeArea()
        }
        .sheet(isPresented: $showPhotoLibrary) {
            PhotoLibraryPicker(image: $cameraImage)
                .ignoresSafeArea()
        }
        .onChange(of: cameraImage) { _, newImage in
            if let img = newImage, selectedImages.count < maxImages {
                withAnimation(.spring()) {
                    selectedImages.append(img)
                }
                cameraImage = nil
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) {
                appearAnimation = true
            }
        }
    }

    private var imageGallery: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(selectedImages.enumerated()), id: \.offset) { index, image in
                    ZStack(alignment: .topTrailing) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: selectedImages.count == 1 ? 300 : 200, height: 220)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(
                                        index == 0 ? CozyTheme.amberHearth.opacity(0.5) : CozyTheme.honeyGold.opacity(0.35),
                                        lineWidth: index == 0 ? 2.5 : 1.5
                                    )
                            )
                            .shadow(color: CozyTheme.walnutBrown.opacity(0.12), radius: 12, x: 0, y: 6)

                        Button {
                            withAnimation(.spring()) {
                                selectedImages.remove(at: index)
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(.white)
                                .shadow(color: .black.opacity(0.3), radius: 4)
                        }
                        .padding(10)
                    }
                    .overlay(alignment: .bottomLeading) {
                        if index == 0 && selectedImages.count > 1 {
                            Text("Primary")
                                .font(CozyTheme.bodyFont(size: 11, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(CozyTheme.amberHearth.opacity(0.8)))
                                .padding(10)
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
        }
    }

    private var emptyPlaceholder: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [CozyTheme.honeyGold.opacity(0.2), Color.clear],
                            center: .center,
                            startRadius: 5,
                            endRadius: 50
                        )
                    )
                    .frame(width: 88, height: 88)

                Image(systemName: "photo.badge.plus")
                    .font(.system(size: 36))
                    .foregroundColor(CozyTheme.amberHearth.opacity(0.6))
            }

            Text("No image selected")
                .font(CozyTheme.serifFont(size: 17, weight: .semibold))
                .foregroundColor(CozyTheme.walnutBrown)

            Text("Take a photo of a room or pick from\nyour library to get started")
                .font(CozyTheme.bodyFont(size: 14))
                .foregroundColor(CozyTheme.warmStone)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 320)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.45))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [10, 8]))
                        .foregroundColor(CozyTheme.softClay.opacity(0.4))
                )
        )
    }

    private var scanRoomButton: some View {
        Button { showRoomScanner = true } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(CozyTheme.sageGreen.opacity(0.1))
                        .frame(width: 42, height: 42)
                    Image(systemName: "sensor.tag.radiowaves.forward")
                        .font(.system(size: 18))
                        .foregroundColor(CozyTheme.sageGreen)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Scan Room with LiDAR")
                        .font(CozyTheme.serifFont(size: 15, weight: .semibold))
                        .foregroundColor(CozyTheme.espresso)
                    Text(roomScanner.scanCompleted ? roomScanner.dimensions.summary : "Get precise room dimensions")
                        .font(CozyTheme.bodyFont(size: 12))
                        .foregroundColor(roomScanner.scanCompleted ? CozyTheme.mossGreen : CozyTheme.warmStone)
                }

                Spacer()

                Image(systemName: roomScanner.scanCompleted ? "checkmark.circle.fill" : "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(roomScanner.scanCompleted ? CozyTheme.mossGreen : CozyTheme.warmStone)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.65))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                roomScanner.scanCompleted
                                    ? CozyTheme.mossGreen.opacity(0.3)
                                    : CozyTheme.softClay.opacity(0.2),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: CozyTheme.walnutBrown.opacity(0.04), radius: 8, x: 0, y: 3)
            )
        }
        .sheet(isPresented: $showRoomScanner) {
            RoomScannerSheet(scanner: roomScanner)
        }
    }

    private func captureOption(icon: String, title: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(tint.opacity(0.1))
                        .frame(width: 56, height: 56)
                        .overlay(
                            Circle().stroke(tint.opacity(0.12), lineWidth: 1)
                        )
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(tint)
                }
                Text(title)
                    .font(CozyTheme.serifFont(size: 15, weight: .semibold))
                    .foregroundColor(CozyTheme.espresso)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 22)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.65))
                    .shadow(color: tint.opacity(0.08), radius: 10, x: 0, y: 4)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Room Scanner Sheet

struct RoomScannerSheet: View {
    @ObservedObject var scanner: RoomScanner
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [CozyTheme.sageGreen.opacity(0.2), Color.clear],
                                center: .center, startRadius: 5, endRadius: 60
                            )
                        )
                        .frame(width: 120, height: 120)

                    Image(systemName: scanner.isScanning ? "sensor.tag.radiowaves.forward.fill" : "sensor.tag.radiowaves.forward")
                        .font(.system(size: 48))
                        .foregroundColor(CozyTheme.sageGreen)
                        .symbolEffect(.variableColor, isActive: scanner.isScanning)
                }

                VStack(spacing: 8) {
                    Text(scanner.isScanning ? "Scanning..." : (scanner.scanCompleted ? "Scan Complete" : "Room Scanner"))
                        .font(CozyTheme.serifFont(size: 24, weight: .bold))
                        .foregroundColor(CozyTheme.espresso)

                    Text(scanner.isScanning
                         ? "Slowly pan your device around the room"
                         : (scanner.scanCompleted
                            ? scanner.dimensions.summary
                            : "Use LiDAR to capture room dimensions"))
                        .font(CozyTheme.bodyFont(size: 15))
                        .foregroundColor(CozyTheme.walnutBrown.opacity(0.7))
                        .multilineTextAlignment(.center)
                }

                if scanner.scanCompleted {
                    VStack(spacing: 10) {
                        dimensionRow(label: "Width", value: scanner.dimensions.width)
                        dimensionRow(label: "Length", value: scanner.dimensions.length)
                        dimensionRow(label: "Height", value: scanner.dimensions.height)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.white.opacity(0.7))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(CozyTheme.mossGreen.opacity(0.2), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 32)
                }

                if let error = scanner.errorMessage {
                    Text(error)
                        .font(CozyTheme.bodyFont(size: 13))
                        .foregroundColor(CozyTheme.firesideClay)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Spacer()

                if scanner.isScanning {
                    CozyButton(title: "Stop Scanning", icon: "stop.fill", style: .secondary) {
                        scanner.stopScanning()
                    }
                    .padding(.horizontal, 32)
                } else if scanner.scanCompleted {
                    CozyButton(title: "Done", icon: "checkmark") {
                        dismiss()
                    }
                    .padding(.horizontal, 32)
                } else {
                    CozyButton(title: "Start Scanning", icon: "play.fill") {
                        scanner.startScanning()
                    }
                    .padding(.horizontal, 32)
                }
            }
            .padding(.bottom, 30)
            .background(CozyTheme.backgroundGradient.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(CozyTheme.warmStone)
                    }
                }
            }
        }
    }

    private func dimensionRow(label: String, value: Float) -> some View {
        HStack {
            Text(label)
                .font(CozyTheme.bodyFont(size: 14, weight: .medium))
                .foregroundColor(CozyTheme.walnutBrown)
            Spacer()
            Text(String(format: "%.1f m", value))
                .font(CozyTheme.bodyFont(size: 14, weight: .semibold))
                .foregroundColor(CozyTheme.espresso)
        }
    }
}
